# Claude Usage Menubar Widget (macOS)

Tiny Swift menu bar app that starts/stops the `claude-usage` dashboard, with a
"Launch at Login" toggle.

## Build

```sh
swiftc -O menubar-widget/main.swift -o menubar-widget/ClaudeUsageWidget
open -a ... # or just run it detached:
menubar-widget/ClaudeUsageWidget &
```

Expects this repo checked out at `~/claude-usage` (the widget shells out to
`cli.py dashboard --port 8080`).

## Menu

- **Turn On / Off** — starts/kills the dashboard server, opens http://localhost:8080
- **Open Dashboard** — reopens the tab
- **Launch at Login** — writes/removes `~/Library/LaunchAgents/com.domkits.claude-usage-widget.plist`
- **Quit** — stops the server and exits

No dependencies beyond the Swift toolchain that ships with Xcode command line tools.
