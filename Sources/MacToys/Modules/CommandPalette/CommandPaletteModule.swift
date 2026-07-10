import AppKit
import SwiftUI

final class CommandPaletteModule: BaseModule, ObservableObject {
    private let hotkeys = HotkeyManager()
    private var windowController: CommandPaletteWindowController?

    /// Wired up by AppDelegate after construction, so this module doesn't
    /// need a reference back to it.
    var openSettingsHandler: (() -> Void)?
    var quitHandler: (() -> Void)?

    init() {
        super.init(id: "commandPalette", name: "Command Palette",
                    summary: "A fast, customizable launcher for commands, apps, and tools.",
                    iconSystemName: "command")

        hotkeys.register(keyCode: KeyCode.space, modifiers: [.maskAlternate]) { [weak self] in
            self?.toggle()
        }
    }

    override func start() { hotkeys.start() }

    override func stop() {
        hotkeys.stop()
        windowController?.hide()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(CommandPaletteSettingsView())
    }

    private func toggle() {
        if windowController == nil {
            windowController = CommandPaletteWindowController(builtInCommands: builtInCommands())
        }
        guard let windowController else { return }
        if windowController.isVisible {
            windowController.hide()
        } else {
            windowController.show()
        }
    }

    private func builtInCommands() -> [PaletteCommand] {
        [
            PaletteCommand(title: "Open MacToys Settings", subtitle: "MacToys",
                            icon: NSImage(systemSymbolName: "gearshape", accessibilityDescription: nil)) { [weak self] in
                self?.openSettingsHandler?()
            },
            PaletteCommand(title: "Quit MacToys", subtitle: "MacToys",
                            icon: NSImage(systemSymbolName: "power", accessibilityDescription: nil)) { [weak self] in
                self?.quitHandler?()
            },
        ]
    }
}
