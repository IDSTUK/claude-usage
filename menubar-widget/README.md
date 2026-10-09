# Token Dashboard (macOS menu bar app)

A small menu bar app that starts and stops the `claude-usage` dashboard.

## Install

macOS 14+, Xcode (for `swiftc` and `actool`), and python3.

```sh
git clone https://github.com/IDSTUK/claude-usage.git ~/claude-usage
~/claude-usage/menubar-widget/install.sh
```

This builds `Token Dashboard.app`, scans your Claude logs, installs the app to
`/Applications` and launches it. It adds itself as a login item on first run.
The app reads `CLAUDE_USAGE_DIR` and falls back to `~/claude-usage`.

## Panel

- **Switch.** Starts or stops the dashboard server on http://localhost:8080
  and opens it in your browser.
- **Open Dashboard.** Opens the dashboard tab again.
- **Launch at login** and **Quit Token Dashboard.** Quitting also stops the
  server.

`WidgetChrome.swift` is the shared panel design used by all the domkits menu
bar apps; its canonical copy lives in the OmniWidget repo.
