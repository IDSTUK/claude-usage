#!/bin/sh
# Build and launch the macOS menubar widget. Run from the repo root.
set -e
DIR=$(cd "$(dirname "$0")/.." && pwd)
swiftc -O "$DIR/menubar-widget/main.swift" -o "$DIR/menubar-widget/ClaudeUsageWidget"
python3 "$DIR/cli.py" scan
pkill -f ClaudeUsageWidget 2>/dev/null || true
CLAUDE_USAGE_DIR="$DIR" nohup "$DIR/menubar-widget/ClaudeUsageWidget" >/dev/null 2>&1 &
echo "Widget running — look for the chart icon in your menu bar."
