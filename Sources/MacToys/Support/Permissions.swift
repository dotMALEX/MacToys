import AppKit
import ApplicationServices
import IOKit.hid

enum Permissions {
    /// Prompts the system Accessibility permission dialog if not already granted.
    /// Covers AXUIElement window reading/positioning (used by window snapping)
    /// and global mouse monitoring (used by the drag-to-zone overlay).
    @discardableResult
    static func requestAccessibilityIfNeeded() -> Bool {
        let options: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        let trusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
        DebugLog.write("Accessibility trusted=\(trusted)")
        return trusted
    }

    static func openAccessibilitySettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }

    /// Global keyboard shortcuts are implemented with a CGEventTap listening
    /// for keyDown, which macOS gates behind the separate "Input Monitoring"
    /// permission (distinct from Accessibility) since Catalina. Without it,
    /// CGEvent.tapCreate can still return a non-nil tap that simply never
    /// receives events, so this must be checked explicitly rather than
    /// inferred from tap creation succeeding.
    static func hasInputMonitoringAccess() -> Bool {
        IOHIDCheckAccess(kIOHIDRequestTypeListenEvent) == kIOHIDAccessTypeGranted
    }

    @discardableResult
    static func requestInputMonitoringIfNeeded() -> Bool {
        let granted = hasInputMonitoringAccess()
        if !granted {
            IOHIDRequestAccess(kIOHIDRequestTypeListenEvent)
        }
        DebugLog.write("Input Monitoring granted=\(granted)")
        return granted
    }

    static func openInputMonitoringSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!
        NSWorkspace.shared.open(url)
    }

    /// Screen Recording, needed by ScreenCaptureKit (Crop And Lock's live
    /// window thumbnails) — a third, separate TCC category.
    static func hasScreenRecordingAccess() -> Bool {
        CGPreflightScreenCaptureAccess()
    }

    @discardableResult
    static func requestScreenRecordingIfNeeded() -> Bool {
        let granted = hasScreenRecordingAccess()
        if !granted {
            _ = CGRequestScreenCaptureAccess()
        }
        DebugLog.write("Screen Recording granted=\(granted)")
        return granted
    }

    static func openScreenRecordingSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!
        NSWorkspace.shared.open(url)
    }

    /// Automation (controlling another app via Apple Events, e.g. asking
    /// Finder for its selection) — a fourth, separate TCC category. Unlike
    /// the others there's no single "is MacToys authorized for Finder"
    /// check; authorization is per target-app and only observable by trying
    /// an Apple Event and inspecting the error.
    static func openAutomationSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation")!
        NSWorkspace.shared.open(url)
    }
}
