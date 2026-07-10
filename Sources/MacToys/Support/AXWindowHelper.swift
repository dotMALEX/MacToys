import AppKit
import ApplicationServices

/// Accessibility API helpers for locating and repositioning arbitrary
/// windows belonging to other applications.
///
/// Coordinate systems: AXUIElement position/size and
/// AXUIElementCopyElementAtPosition both use Quartz global-display
/// coordinates (origin top-left of the primary screen, Y increasing
/// downward). AppKit's NSScreen/NSEvent coordinates use Cocoa's flipped
/// convention (origin bottom-left of the primary screen, Y increasing
/// upward). All conversions pivot on the primary screen's height, which is
/// `NSScreen.screens[0]` by AppKit convention (the screen containing the
/// menu bar).
enum AXWindowHelper {

    // MARK: - Coordinate conversion

    static func convertCocoaRectToAX(_ rect: CGRect) -> CGRect? {
        guard let mainScreen = NSScreen.screens.first else { return nil }
        let mainHeight = mainScreen.frame.height
        let axY = mainHeight - rect.origin.y - rect.height
        return CGRect(x: rect.origin.x, y: axY, width: rect.width, height: rect.height)
    }

    static func convertAXRectToCocoa(_ rect: CGRect) -> CGRect {
        guard let mainScreen = NSScreen.screens.first else { return rect }
        let mainHeight = mainScreen.frame.height
        let cocoaY = mainHeight - rect.origin.y - rect.height
        return CGRect(x: rect.origin.x, y: cocoaY, width: rect.width, height: rect.height)
    }

    // MARK: - Locating windows

    /// Finds the AX window element at a point given in Quartz global
    /// coordinates (top-left origin) — matches `CGEvent.location`.
    static func windowElement(atPoint point: CGPoint) -> AXUIElement? {
        var element: AXUIElement?
        let result = AXUIElementCopyElementAtPosition(AXUIElementCreateSystemWide(), Float(point.x), Float(point.y), &element)
        guard result == .success, let element else { return nil }
        return windowAncestor(of: element)
    }

    static func focusedWindow() -> AXUIElement? {
        guard let app = NSWorkspace.shared.frontmostApplication else { return nil }
        let axApp = AXUIElementCreateApplication(app.processIdentifier)
        guard let value = attribute(axApp, kAXFocusedWindowAttribute as CFString), value.isWindow else { return nil }
        return value.element
    }

    private static func windowAncestor(of element: AXUIElement) -> AXUIElement? {
        var current = element
        for _ in 0..<32 {
            if role(of: current) == (kAXWindowRole as String) {
                return current
            }
            if let windowAttr = attribute(current, kAXWindowAttribute as CFString), windowAttr.isWindow {
                return windowAttr.element
            }
            guard let parent = attribute(current, kAXParentAttribute as CFString), parent.isWindow else {
                return nil
            }
            current = parent.element
        }
        return nil
    }

    // MARK: - Frame get/set

    static func frame(of window: AXUIElement) -> CGRect? {
        guard let posValue = rawAttribute(window, kAXPositionAttribute as CFString),
              let sizeValue = rawAttribute(window, kAXSizeAttribute as CFString) else {
            return nil
        }
        var point = CGPoint.zero
        var size = CGSize.zero
        guard AXValueGetValue(posValue as! AXValue, .cgPoint, &point),
              AXValueGetValue(sizeValue as! AXValue, .cgSize, &size) else {
            return nil
        }
        return CGRect(origin: point, size: size)
    }

    static func setFrame(_ frame: CGRect, for window: AXUIElement) {
        var position = frame.origin
        var size = frame.size
        if let positionValue = AXValueCreate(.cgPoint, &position) {
            AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, positionValue)
        }
        if let sizeValue = AXValueCreate(.cgSize, &size) {
            AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, sizeValue)
        }
        // Re-apply position: some apps clamp/reflow size in a way that shifts origin.
        if let positionValue = AXValueCreate(.cgPoint, &position) {
            AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, positionValue)
        }
    }

    static func isMovable(_ window: AXUIElement) -> Bool {
        var settable: DarwinBoolean = false
        let result = AXUIElementIsAttributeSettable(window, kAXPositionAttribute as CFString, &settable)
        return result == .success && settable.boolValue
    }

    static func title(of window: AXUIElement) -> String? {
        guard let value = rawAttribute(window, kAXTitleAttribute as CFString) else { return nil }
        return value as? String
    }

    // MARK: - Attribute plumbing

    private struct AttributeValue {
        let raw: CFTypeRef
        var isWindow: Bool { CFGetTypeID(raw) == AXUIElementGetTypeID() }
        var element: AXUIElement { raw as! AXUIElement }
    }

    private static func attribute(_ element: AXUIElement, _ name: CFString) -> AttributeValue? {
        guard let raw = rawAttribute(element, name) else { return nil }
        return AttributeValue(raw: raw)
    }

    private static func rawAttribute(_ element: AXUIElement, _ name: CFString) -> CFTypeRef? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, name, &value) == .success, let value else { return nil }
        return value
    }

    private static func role(of element: AXUIElement) -> String? {
        guard let value = rawAttribute(element, kAXRoleAttribute as CFString) else { return nil }
        return value as? String
    }
}
