import AppKit
import ApplicationServices

enum WorkspaceCapture {
    static func captureCurrentLayout() -> [WorkspaceApp] {
        var result: [WorkspaceApp] = []
        for app in NSWorkspace.shared.runningApplications where app.activationPolicy == .regular {
            guard let bundleID = app.bundleIdentifier, let name = app.localizedName else { continue }
            let axApp = AXUIElementCreateApplication(app.processIdentifier)
            guard let window = firstWindow(of: axApp), let frame = AXWindowHelper.frame(of: window) else { continue }
            result.append(WorkspaceApp(bundleIdentifier: bundleID, appName: name, frame: frame))
        }
        return result
    }

    static func firstWindow(of axApp: AXUIElement) -> AXUIElement? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(axApp, kAXWindowsAttribute as CFString, &value) == .success,
              let windows = value as? [AXUIElement], let first = windows.first else {
            return nil
        }
        return first
    }
}
