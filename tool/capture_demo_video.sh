#!/usr/bin/env bash
# Records the README demo video on an iOS simulator.
#
# Usage: tool/capture_demo_video.sh <simulator-udid>
#
# The integration test walks the app at a human pace and writes `start` and
# `stop` files; this script records the simulator between the two with
# `xcrun simctl io recordVideo`, then uses ffmpeg to write:
#   docs/demo/gather-demo.mp4  H.264, 720 px tall, for the link in the README
#   docs/demo/gather-demo.gif  320 px wide, shown inline in the README
# Set the status bar first with
# `xcrun simctl status_bar <udid> override --time 9:41`.
set -euo pipefail

udid="${1:?Pass the simulator UDID}"
command -v ffmpeg >/dev/null || { echo "ffmpeg is required" >&2; exit 1; }

out_dir="$(cd "$(dirname "$0")/.." && pwd)/docs/demo"
work_dir="$(mktemp -d)"
raw="$work_dir/raw.mp4"
recorder=""
cleanup() {
  [ -n "$recorder" ] && kill -INT "$recorder" 2>/dev/null || true
  kill "${watcher:-}" 2>/dev/null || true
  rm -rf "$work_dir"
}
trap cleanup EXIT

mkdir -p "$out_dir"

(
  until [ -e "$work_dir/start" ]; do sleep 0.1; done
  xcrun simctl io "$udid" recordVideo --codec=h264 --force "$raw" \
    2>"$work_dir/recorder.log" &
  rec=$!
  # Wait for the recorder to say it has started (at most ten seconds).
  for _ in $(seq 100); do
    grep -q "Recording started" "$work_dir/recorder.log" && break
    sleep 0.1
  done
  touch "$work_dir/recording"
  echo "recording"
  until [ -e "$work_dir/stop" ]; do sleep 0.1; done
  kill -INT "$rec"
  wait "$rec" || true
  echo "stopped"
  touch "$work_dir/done"
) &
watcher=$!

flutter test integration_test/demo_video_test.dart \
  -d "$udid" \
  --dart-define=RECORD_DIR="$work_dir"

until [ -e "$work_dir/done" ]; do sleep 0.2; done

ffmpeg -y -loglevel error -i "$raw" \
  -vf "scale=-2:720,fps=30" -c:v libx264 -pix_fmt yuv420p -crf 26 \
  -movflags +faststart -an "$out_dir/gather-demo.mp4"

ffmpeg -y -loglevel error -i "$raw" \
  -vf "fps=10,scale=320:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128:stats_mode=diff[p];[b][p]paletteuse=dither=sierra2_4a:diff_mode=rectangle" \
  "$out_dir/gather-demo.gif"

ls -lh "$out_dir"
