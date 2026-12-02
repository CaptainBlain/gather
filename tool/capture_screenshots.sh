#!/usr/bin/env bash
# Captures the README screenshots on an iOS simulator.
#
# Usage: tool/capture_screenshots.sh <simulator-udid>
#
# The integration test drives the app and, for each shot, writes a request
# file. This script answers each request with `xcrun simctl io screenshot`,
# so the images include the simulator's status bar (set it first with
# `xcrun simctl status_bar <udid> override --time 9:41`).
set -euo pipefail

udid="${1:?Pass the simulator UDID}"
out_dir="$(cd "$(dirname "$0")/.." && pwd)/docs/screenshots"
work_dir="$(mktemp -d)"
trap 'kill "${watcher:-}" 2>/dev/null || true; wait "${watcher:-}" 2>/dev/null || true; rm -rf "$work_dir"' EXIT

mkdir -p "$out_dir"

(
  while true; do
    for request in "$work_dir"/*.request; do
      [ -e "$request" ] || continue
      name="$(basename "$request" .request)"
      xcrun simctl io "$udid" screenshot --type=png "$work_dir/$name.png" >/dev/null 2>&1
      # Half resolution keeps the repo light; the README shows them small.
      sips --resampleHeight 1311 "$work_dir/$name.png" --out "$out_dir/$name.png" >/dev/null
      rm -f "$request"
      echo "captured $name"
    done
    sleep 0.2
  done
) &
watcher=$!

flutter test integration_test/screenshots_test.dart \
  -d "$udid" \
  --dart-define=SCREENSHOT_DIR="$work_dir"
