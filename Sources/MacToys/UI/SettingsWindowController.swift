import AppKit
import SwiftUI

final class SettingsWindowController: NSWindowController, NSWindowDelegate {
    convenience init(modules: [ModuleDescriptor]) {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 860, height: 580),
                               styleMask: [.titled, .closable, .miniaturizable, .resizable],
                               backing: .buffered,
                               defer: false)
        window.title = "MacToys"
        window.center()
        window.contentView = NSHostingView(rootView: ContentView(modules: modules))
        window.isReleasedWhenClosed = false
        self.init(window: window)
        window.delegate = self
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}
