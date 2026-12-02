#!/usr/bin/env bash
# Writes config/firebase.local.json (git ignored) from a Firebase project's
# registered iOS, Android and (optionally) web apps, using the Firebase CLI.
#
# Usage:
#   tool/write_firebase_config.sh <project-id> <ios-app-id> <android-app-id> [web-app-id] [account]
#
# Pass an empty string for web-app-id to skip the web app but still give an
# account.
set -euo pipefail

project="${1:?Pass the Firebase project id}"
ios_app="${2:?Pass the iOS app id}"
android_app="${3:?Pass the Android app id}"
web_app="${4:-}"
account_args=()
if [ -n "${5:-}" ]; then account_args=(--account "$5"); fi

root="$(cd "$(dirname "$0")/.." && pwd)"
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
ios_plist="$work_dir/GoogleService-Info.plist"
android_json="$work_dir/google-services.json"
web_json="$work_dir/web.json"

firebase apps:sdkconfig IOS "$ios_app" --project "$project" ${account_args[@]+"${account_args[@]}"} --out "$ios_plist" >/dev/null
firebase apps:sdkconfig ANDROID "$android_app" --project "$project" ${account_args[@]+"${account_args[@]}"} --out "$android_json" >/dev/null
if [ -n "$web_app" ]; then
  firebase apps:sdkconfig WEB "$web_app" --project "$project" ${account_args[@]+"${account_args[@]}"} --json 2>/dev/null >"$web_json"
fi

python3 - "$ios_plist" "$android_json" "$web_json" "$root/config/firebase.local.json" <<'PY'
import json, os, plistlib, sys

ios_path, android_path, web_path, out_path = sys.argv[1:5]
with open(ios_path, 'rb') as f:
    ios = plistlib.load(f)
with open(android_path) as f:
    android = json.load(f)
client = android['client'][0]
config = {
    'GATHER_BACKEND': 'firebase',
    'FIREBASE_PROJECT_ID': ios['PROJECT_ID'],
    'FIREBASE_MESSAGING_SENDER_ID': ios['GCM_SENDER_ID'],
    'FIREBASE_STORAGE_BUCKET': ios['STORAGE_BUCKET'],
    'FIREBASE_IOS_API_KEY': ios['API_KEY'],
    'FIREBASE_IOS_APP_ID': ios['GOOGLE_APP_ID'],
    'FIREBASE_IOS_BUNDLE_ID': ios['BUNDLE_ID'],
    'FIREBASE_ANDROID_API_KEY': client['api_key'][0]['current_key'],
    'FIREBASE_ANDROID_APP_ID': client['client_info']['mobilesdk_app_id'],
}
if os.path.exists(web_path):
    with open(web_path) as f:
        web = json.load(f)['result']['sdkConfig']
    config.update({
        'FIREBASE_WEB_API_KEY': web['apiKey'],
        'FIREBASE_WEB_APP_ID': web['appId'],
        'FIREBASE_AUTH_DOMAIN': web['authDomain'],
    })
with open(out_path, 'w') as f:
    json.dump(config, f, indent=2)
    f.write('\n')
print(f'Wrote {out_path}')
PY
