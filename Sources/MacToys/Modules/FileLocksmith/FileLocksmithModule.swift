import AppKit
import SwiftUI

final class FileLocksmithModule: BaseModule {
    private let hotkeys = HotkeyManager()
    private var panelController: FileLocksmithPanelController?

    init() {
        super.init(id: "fileLocksmith", name: "File Locksmith",
                    summary: "See which processes have a given file open.",
                    iconSystemName: "lock.doc")

        hotkeys.register(keyCode: KeyCode.l, modifiers: [.maskControl, .maskAlternate]) { [weak self] in
            self?.checkSelection()
        }
    }

    override func start() { hotkeys.start() }

    override func stop() {
        hotkeys.stop()
        panelController?.closePanel()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(FileLocksmithSettingsView())
    }

    private func checkSelection() {
        let result = FinderSelectionQuery.selectedPath()
        if panelController == nil {
            panelController = FileLocksmithPanelController()
        }
        panelController?.show(selectionResult: result)
    }
}
