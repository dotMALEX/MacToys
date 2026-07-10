import AppKit
import ApplicationServices

enum WorkspaceLauncher {
    static func launch(_ workspace: Workspace) {
        for app in workspace.apps {
            launch(app)
        }
    }

    private static func launch(_ app: WorkspaceApp) {
        if let running = NSWorkspace.shared.runningApplications.first(where: { $0.bundleIdentifier == app.bundleIdentifier }) {
            positionWindow(pid: running.processIdentifier, frame: app.frame)
            return
        }

        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app.bundleIdentifier) else { return }
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration()) { runningApp, _ in
            guard let runningApp else { return }
            // Give the app a moment to create its window before positioning it —
            // there's no notification for "first window appeared" via public API.
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                positionWindow(pid: runningApp.processIdentifier, frame: app.frame)
            }
        }
    }

    private static func positionWindow(pid: pid_t, frame: CGRect) {
        let axApp = AXUIElementCreateApplication(pid)
        guard let window = WorkspaceCapture.firstWindow(of: axApp) else { return }
        AXWindowHelper.setFrame(frame, for: window)
    }
}
