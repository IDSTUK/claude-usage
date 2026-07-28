import Cocoa

// ponytail: repo location = CLAUDE_USAGE_DIR or ~/claude-usage; hardcode-free so any user can build it.
let dashboardDir = ProcessInfo.processInfo.environment["CLAUDE_USAGE_DIR"] ?? NSHomeDirectory() + "/claude-usage"
let dashboardURL = URL(string: "http://localhost:8080")!
let widgetBinaryPath = dashboardDir + "/menubar-widget/ClaudeUsageWidget"
let launchAgentLabel = "com.domkits.claude-usage-widget"
let launchAgentPath = NSHomeDirectory() + "/Library/LaunchAgents/\(launchAgentLabel).plist"

final class AppDelegate: NSObject, NSApplicationDelegate {
    let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    var toggleItem: NSMenuItem!
    var loginItem: NSMenuItem!
    var serverProcess: Process?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.button?.image = NSImage(systemSymbolName: "chart.bar.fill", accessibilityDescription: "Claude Usage")
        statusItem.button?.image?.isTemplate = true

        let menu = NSMenu()
        toggleItem = NSMenuItem(title: "Turn On", action: #selector(toggle), keyEquivalent: "")
        toggleItem.target = self
        menu.addItem(toggleItem)
        menu.addItem(.separator())
        let openItem = NSMenuItem(title: "Open Dashboard", action: #selector(openDashboard), keyEquivalent: "")
        openItem.target = self
        menu.addItem(openItem)
        menu.addItem(.separator())
        loginItem = NSMenuItem(title: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        loginItem.target = self
        loginItem.state = FileManager.default.fileExists(atPath: launchAgentPath) ? .on : .off
        menu.addItem(loginItem)
        menu.addItem(.separator())
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        statusItem.menu = menu

        updateState(on: false)
    }

    func updateState(on: Bool) {
        toggleItem.title = on ? "Turn Off" : "Turn On"
        statusItem.button?.appearsDisabled = !on
    }

    @objc func toggle() {
        if let p = serverProcess, p.isRunning {
            p.terminate()
            serverProcess = nil
            updateState(on: false)
        } else {
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/env")
            p.arguments = ["python3", "cli.py", "dashboard", "--port", "8080"]
            p.currentDirectoryURL = URL(fileURLWithPath: dashboardDir)
            p.standardOutput = FileHandle.nullDevice
            p.standardError = FileHandle.nullDevice
            do {
                try p.run()
                serverProcess = p
                updateState(on: true)
                NSWorkspace.shared.open(dashboardURL)
            } catch {
                updateState(on: false)
            }
        }
    }

    @objc func openDashboard() {
        NSWorkspace.shared.open(dashboardURL)
    }

    @objc func toggleLaunchAtLogin() {
        if loginItem.state == .on {
            run("/bin/launchctl", ["unload", "-w", launchAgentPath])
            try? FileManager.default.removeItem(atPath: launchAgentPath)
            loginItem.state = .off
        } else {
            let plist = """
            <?xml version="1.0" encoding="UTF-8"?>
            <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
            <plist version="1.0">
            <dict>
                <key>Label</key>
                <string>\(launchAgentLabel)</string>
                <key>ProgramArguments</key>
                <array>
                    <string>\(widgetBinaryPath)</string>
                </array>
                <key>EnvironmentVariables</key>
                <dict>
                    <key>CLAUDE_USAGE_DIR</key>
                    <string>\(dashboardDir)</string>
                </dict>
                <key>RunAtLoad</key>
                <true/>
                <key>KeepAlive</key>
                <false/>
            </dict>
            </plist>
            """
            try? FileManager.default.createDirectory(atPath: NSHomeDirectory() + "/Library/LaunchAgents", withIntermediateDirectories: true)
            try? plist.write(toFile: launchAgentPath, atomically: true, encoding: .utf8)
            run("/bin/launchctl", ["load", "-w", launchAgentPath])
            loginItem.state = .on
        }
    }

    func run(_ path: String, _ args: [String]) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = args
        try? p.run()
        p.waitUntilExit()
    }

    @objc func quit() {
        serverProcess?.terminate()
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
