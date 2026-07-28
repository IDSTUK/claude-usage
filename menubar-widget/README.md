# Claude Usage Menubar Widget (macOS)

Tiny Swift menu bar app that starts/stops the `claude-usage` dashboard, with a
"Launch at Login" toggle.

## Install

macOS + Xcode command line tools (`xcode-select --install`) + python3.

```sh
git clone https://github.com/IDSTUK/claude-usage.git ~/claude-usage
sh ~/claude-usage/menubar-widget/install.sh
```

Builds the widget, scans your Claude logs, and launches it. Works from any
checkout path — the widget reads `CLAUDE_USAGE_DIR`, defaulting to `~/claude-usage`.

## Menu

- **Turn On / Off** — starts/kills the dashboard server, opens http://localhost:8080
- **Open Dashboard** — reopens the tab
- **Launch at Login** — writes/removes `~/Library/LaunchAgents/com.domkits.claude-usage-widget.plist`
- **Quit** — stops the server and exits

No dependencies beyond the Swift toolchain that ships with Xcode command line tools.
