import AppKit
import Combine
import SwiftUI

// The claude-usage checkout: CLAUDE_USAGE_DIR, or ~/claude-usage.
let dashboardDir = ProcessInfo.processInfo.environment["CLAUDE_USAGE_DIR"] ?? NSHomeDirectory() + "/claude-usage"
let dashboardPort = 8080
let dashboardURL = URL(string: "http://localhost:\(dashboardPort)")!

/// Starts and stops the Python dashboard server.
@MainActor
final class Server: ObservableObject {
    @Published private(set) var isRunning = false
    @Published private(set) var error: String?
    private var process: Process?

    func setRunning(_ on: Bool) {
        on ? start() : stop()
    }

    private func start() {
        guard process == nil else { return }
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        // The CLI binds the port, then opens the browser itself.
        p.arguments = ["python3", "cli.py", "dashboard", "--port", "\(dashboardPort)"]
        p.currentDirectoryURL = URL(fileURLWithPath: dashboardDir)
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        p.terminationHandler = { [weak self] proc in
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    guard let self, self.process === proc else { return }
                    self.process = nil
                    self.isRunning = false
                    if proc.terminationReason == .exit && proc.terminationStatus != 0 {
                        self.error = "The dashboard stopped. Is port \(dashboardPort) already in use?"
                    }
                }
            }
        }
        do {
            try p.run()
            process = p
            isRunning = true
            error = nil
        } catch {
            self.error = "Couldn't start the dashboard: \(error.localizedDescription)"
        }
    }

    func stop() {
        let p = process
        process = nil
        p?.terminate()
        isRunning = false
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let server = Server()
    private var panel: StatusPanel!
    private var cancellables: Set<AnyCancellable> = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        panel = StatusPanel(statusItem: item) { DashboardPanel(server: server) }
        server.$isRunning
            .sink { on in
                item.button?.image = Chrome.menuBarSymbol(on ? "chart.bar.fill" : "chart.bar",
                                                          description: "Token Dashboard")
            }
            .store(in: &cancellables)
        LoginItem.shared.enableOnFirstRun()
    }

    func applicationWillTerminate(_ notification: Notification) {
        server.stop()
    }
}

struct DashboardPanel: View {
    @ObservedObject var server: Server

    var body: some View {
        PanelHeader(title: "Token Dashboard",
                    status: server.isRunning ? "Running on localhost:\(dashboardPort)" : "Off") {
            MasterSwitch(isOn: Binding(get: { server.isRunning }, set: { server.setRunning($0) }))
        }

        if let error = server.error {
            Text(error)
                .font(Chrome.captionFont)
                .foregroundStyle(.orange)
                .fixedSize(horizontal: false, vertical: true)
        }

        Divider()

        ActionRow(title: "Open Dashboard", isEnabled: server.isRunning) {
            NSWorkspace.shared.open(dashboardURL)
        }
        Text("Shows Claude Code token spend from your local transcripts.")
            .font(Chrome.captionFont)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)

        PanelFooter()
    }
}

@main
enum Main {
    @MainActor static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}
