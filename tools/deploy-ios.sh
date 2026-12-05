#!/usr/bin/env bash
# Build the iPhone app on a Mac, install it on the connected iPhone and launch it.
#   bash tools/deploy-ios.sh            pull, build, install, run
#   bash tools/deploy-ios.sh --no-pull  skip git pull
# Variable: API_URL (default https://api.umoja.click)
set -euo pipefail
API_URL="${API_URL:-https://api.umoja.click}"
REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

say() { printf '\n\033[1;36m== %s\033[0m\n' "$*"; }

say "Tools"
command -v flutter >/dev/null || { echo "flutter not found in PATH"; exit 1; }
command -v xcodebuild >/dev/null || { echo "Xcode not found (install it from the App Store)"; exit 1; }
xcodebuild -version | head -1
flutter --version | head -2

if [ "${1:-}" != "--no-pull" ]; then
  say "git pull"
  git pull origin claude/cool-darwin-xtyb99
fi

say "Dependencies"
cd app
flutter pub get
# CocoaPods needs its spec repo up to date the first time.
if [ ! -d "$HOME/.cocoapods/repos" ]; then pod repo update; fi

say "iPhone"
# Physical iOS devices only (not the simulator).
DEVICE="$(flutter devices --machine 2>/dev/null | python3 -c "
import json,sys
d=[x for x in json.load(sys.stdin) if x.get('targetPlatform')=='ios' and not x.get('emulator')]
print(d[0]['id'] if d else '')")"
if [ -z "$DEVICE" ]; then
  echo "No iPhone found. Plug it in, unlock it, tap 'Trust' and enable Settings > Privacy & Security > Developer Mode."
  exit 1
fi
echo "iPhone: $DEVICE"

say "Build + install + launch"
echo "(first time: if it fails on signing, run:  open ios/Runner.xcworkspace  and pick your Team in Signing & Capabilities)"
flutter run --release -d "$DEVICE" --dart-define=API_URL="$API_URL"
