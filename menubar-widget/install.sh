#!/bin/zsh
# Builds Token Dashboard.app, signs it, installs it to /Applications and launches it.
set -euo pipefail
cd "$(dirname "$0")"

NAME="Token Dashboard"
EXEC=TokenDashboard
APP="build/$NAME.app"
DEST="/Applications/$NAME.app"

rm -rf build
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Resources/Info.plist "$APP/Contents/Info.plist"

swiftc -O -swift-version 5 \
    -target "$(uname -m)-apple-macos14.0" \
    -o "$APP/Contents/MacOS/$EXEC" \
    *.swift

xcrun actool "$PWD/Resources/AppIcon.icon" --compile "$PWD/$APP/Contents/Resources" \
    --platform macosx --minimum-deployment-target 14.0 --app-icon AppIcon \
    --output-partial-info-plist "$PWD/build/icon.plist" >/dev/null

IDENTITY=$(security find-identity -v -p codesigning | awk -F'"' '/Apple Development|Developer ID/ {print $2; exit}')
codesign --force --options runtime --sign "${IDENTITY:--}" "$APP"

# Retire the old bare-binary widget and its LaunchAgent; the app registers
# itself as a login item instead.
OLD_AGENT="$HOME/Library/LaunchAgents/com.domkits.claude-usage-widget.plist"
launchctl bootout "gui/$(id -u)/com.domkits.claude-usage-widget" 2>/dev/null || true
rm -f "$OLD_AGENT" ClaudeUsageWidget
pkill -x ClaudeUsageWidget 2>/dev/null || true

python3 ../cli.py scan >/dev/null 2>&1 || true

pkill -x "$EXEC" 2>/dev/null || true
while pgrep -x "$EXEC" >/dev/null; do sleep 0.1; done
rm -rf "$DEST"
cp -R "$APP" "$DEST"
open "$DEST" 2>/dev/null || { sleep 1; open "$DEST"; }
echo "Installed $DEST (signed with: ${IDENTITY:-ad-hoc})"
