import AppKit
import SwiftUI

final class PeekModule: BaseModule {
    private let hotkeys = HotkeyManager()

    init() {
        super.init(id: "peek", name: "Peek",
                    summary: "Preview the Finder selection without opening an app.",
                    iconSystemName: "eye")

        hotkeys.register(keyCode: KeyCode.q, modifiers: [.maskControl, .maskAlternate]) { [weak self] in
            self?.previewSelection()
        }
    }

    override func start() { hotkeys.start() }
    override func stop() { hotkeys.stop() }

    override func makeSettingsView() -> AnyView {
        AnyView(PeekSettingsView())
    }

    private func previewSelection() {
        let point = NSEvent.mouseLocation
        switch FinderSelectionQuery.selectedPaths() {
        case .paths(let paths):
            QuickLookPreview.preview(paths: paths)
        case .noSelection:
            StatusFlash.show(text: "No files selected in Finder", near: point, color: .systemOrange)
        case .notAuthorized:
            StatusFlash.show(text: "Not authorized to control Finder", near: point, color: .systemRed)
        case .otherError(let message):
            StatusFlash.show(text: message, near: point, color: .systemRed)
        }
    }
}
