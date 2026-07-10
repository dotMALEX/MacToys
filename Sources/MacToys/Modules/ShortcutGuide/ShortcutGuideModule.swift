import AppKit
import SwiftUI

final class ShortcutGuideModule: BaseModule {
    private let hotkeys = HotkeyManager()
    private var windowController: ShortcutGuideWindowController?

    init() {
        super.init(id: "shortcutGuide", name: "Shortcut Guide",
                    summary: "Look up keyboard shortcuts for the frontmost app.",
                    iconSystemName: "questionmark.square")

        hotkeys.register(keyCode: KeyCode.g, modifiers: [.maskControl, .maskAlternate]) { [weak self] in
            self?.showGuide()
        }
    }

    override func start() { hotkeys.start() }

    override func stop() {
        hotkeys.stop()
        windowController?.close()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(ShortcutGuideSettingsView())
    }

    private func showGuide() {
        guard let app = NSWorkspace.shared.frontmostApplication else { return }
        // Compute shortcuts from the target app *before* activating ourselves,
        // otherwise frontmostApplication would already be us by then.
        let shortcuts = MenuShortcutReader.shortcuts(for: app)

        windowController = ShortcutGuideWindowController(appName: app.localizedName ?? "App", shortcuts: shortcuts)
        NSApp.activate(ignoringOtherApps: true)
        windowController?.window?.center()
        windowController?.showWindow(nil)
    }
}
