import AppKit
import SwiftUI

final class PowerRenameModule: BaseModule {
    private let hotkeys = HotkeyManager()
    private var panelController: PowerRenamePanelController?

    init() {
        super.init(id: "powerRename", name: "PowerRename",
                    summary: "Bulk rename files with search/replace, regex, and a live preview.",
                    iconSystemName: "textformat.abc")

        hotkeys.register(keyCode: KeyCode.m, modifiers: [.maskControl, .maskAlternate]) { [weak self] in
            self?.openForSelection()
        }
    }

    override func start() { hotkeys.start() }

    override func stop() {
        hotkeys.stop()
        panelController?.closePanel()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(PowerRenameSettingsView())
    }

    private func openForSelection() {
        let point = NSEvent.mouseLocation
        switch FinderSelectionQuery.selectedPaths() {
        case .paths(let paths):
            if panelController == nil { panelController = PowerRenamePanelController() }
            panelController?.show(paths: paths)
        case .noSelection:
            StatusFlash.show(text: "No files selected in Finder", near: point, color: .systemOrange)
        case .notAuthorized:
            StatusFlash.show(text: "Not authorized to control Finder", near: point, color: .systemRed)
        case .otherError(let message):
            StatusFlash.show(text: message, near: point, color: .systemRed)
        }
    }
}
