import ApplicationServices
import CoreGraphics

/// No public API resolves an AXUIElement window to its CGWindowID — needed
/// to correlate an Accessibility-focused window with a ScreenCaptureKit
/// SCWindow. `_AXUIElementGetWindow` is an undocumented but long-stable AX
/// symbol commonly relied on for exactly this bridging purpose.
@_silgen_name("_AXUIElementGetWindow")
private func _AXUIElementGetWindow(_ element: AXUIElement, _ identifier: UnsafeMutablePointer<CGWindowID>) -> AXError

enum AXWindowIDBridge {
    static func windowID(for element: AXUIElement) -> CGWindowID? {
        var identifier: CGWindowID = 0
        let result = _AXUIElementGetWindow(element, &identifier)
        return result == .success ? identifier : nil
    }
}
