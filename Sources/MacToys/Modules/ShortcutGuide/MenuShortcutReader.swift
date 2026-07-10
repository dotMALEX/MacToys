import AppKit
import ApplicationServices

struct MenuShortcut: Identifiable {
    let id = UUID()
    let path: String
    let shortcut: String
}

/// Walks the frontmost app's own AXMenuBar to list its keyboard shortcuts,
/// so the guide always matches what that specific app actually supports
/// rather than a hand-maintained database. Only covers shortcuts with a
/// plain character key (`AXMenuItemCmdChar`) — glyph-only shortcuts (arrow
/// keys, delete, etc.) are skipped as an acceptable MVP simplification.
enum MenuShortcutReader {
    static func shortcuts(for app: NSRunningApplication) -> [MenuShortcut] {
        let axApp = AXUIElementCreateApplication(app.processIdentifier)
        var menuBarValue: CFTypeRef?
        guard AXUIElementCopyAttributeValue(axApp, kAXMenuBarAttribute as CFString, &menuBarValue) == .success,
              let menuBarValue else {
            return []
        }
        let menuBar = menuBarValue as! AXUIElement
        var results: [MenuShortcut] = []
        for menuBarItem in children(of: menuBar) {
            let title = stringAttribute(menuBarItem, kAXTitleAttribute as CFString) ?? ""
            for menu in children(of: menuBarItem) {
                collect(menu: menu, path: [title], into: &results)
            }
        }
        return results
    }

    private static func collect(menu: AXUIElement, path: [String], into results: inout [MenuShortcut]) {
        for item in children(of: menu) {
            let title = stringAttribute(item, kAXTitleAttribute as CFString) ?? ""
            guard !title.isEmpty else { continue }

            if let shortcut = shortcutString(for: item) {
                results.append(MenuShortcut(path: (path + [title]).joined(separator: " ▸ "), shortcut: shortcut))
            }

            for submenu in children(of: item) {
                collect(menu: submenu, path: path + [title], into: &results)
            }
        }
    }

    private static func shortcutString(for menuItem: AXUIElement) -> String? {
        guard let charString = stringAttribute(menuItem, kAXMenuItemCmdCharAttribute as CFString), !charString.isEmpty else {
            return nil
        }

        var modifiersValue: CFTypeRef?
        AXUIElementCopyAttributeValue(menuItem, kAXMenuItemCmdModifiersAttribute as CFString, &modifiersValue)
        let modifiers = (modifiersValue as? NSNumber)?.intValue ?? 0

        var symbols = ""
        if modifiers & 0x04 != 0 { symbols += "⌃" }
        if modifiers & 0x02 != 0 { symbols += "⌥" }
        if modifiers & 0x01 != 0 { symbols += "⇧" }
        if modifiers & 0x08 == 0 { symbols += "⌘" }

        return symbols + charString.uppercased()
    }

    // MARK: - AX plumbing

    private static func children(of element: AXUIElement) -> [AXUIElement] {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXChildrenAttribute as CFString, &value) == .success,
              let array = value as? [AXUIElement] else {
            return []
        }
        return array
    }

    private static func stringAttribute(_ element: AXUIElement, _ attribute: CFString) -> String? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, attribute, &value) == .success else { return nil }
        return value as? String
    }
}
