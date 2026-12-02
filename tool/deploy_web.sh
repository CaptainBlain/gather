#!/usr/bin/env bash
# Builds the web app against Cloud Firestore and deploys it to Firebase
# Hosting. Deploys hosting only: rules and data are left alone.
#
# Needs config/firebase.local.json with the web app's settings (see
# tool/write_firebase_config.sh).
#
# Usage: tool/deploy_web.sh [account]
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
config="$root/config/firebase.local.json"
account_args=()
if [ -n "${1:-}" ]; then account_args=(--account "$1"); fi

if [ ! -f "$config" ]; then
  echo "Missing $config. Run tool/write_firebase_config.sh first." >&2
  exit 1
fi

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
defines="$work_dir/web-defines.json"

# Pass the web build only the settings it uses, so the mobile app ids are not
# compiled into the JavaScript.
project="$(python3 - "$config" "$defines" <<'PY'
import json, sys

source, out = sys.argv[1:3]
with open(source) as f:
    config = json.load(f)
keys = [
    'FIREBASE_PROJECT_ID',
    'FIREBASE_MESSAGING_SENDER_ID',
    'FIREBASE_STORAGE_BUCKET',
    'FIREBASE_WEB_API_KEY',
    'FIREBASE_WEB_APP_ID',
    'FIREBASE_AUTH_DOMAIN',
]
missing = [key for key in keys if not config.get(key)]
if missing:
    sys.exit('Missing in firebase.local.json: ' + ', '.join(missing)
             + '. Pass the web app id to tool/write_firebase_config.sh.')
defines = {'GATHER_BACKEND': 'firebase', **{key: config[key] for key in keys}}
with open(out, 'w') as f:
    json.dump(defines, f)
print(config['FIREBASE_PROJECT_ID'])
PY
)"

cd "$root"
# No service worker caching, so a new release reaches returning visitors on
# their next visit. Browsers holding a worker from an earlier build get one
# that clears its caches and unregisters itself.
flutter build web --release --pwa-strategy=none --dart-define-from-file="$defines"
cp "$root/tool/web/flutter_service_worker.js" "$root/build/web/flutter_service_worker.js"
firebase deploy --only hosting --project "$project" ${account_args[@]+"${account_args[@]}"}
echo "Deployed to https://$project.web.app"
