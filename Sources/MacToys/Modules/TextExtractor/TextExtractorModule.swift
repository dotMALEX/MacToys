import AppKit
import SwiftUI

final class TextExtractorModule: BaseModule {
    private let hotkeys = HotkeyManager()

    init() {
        super.init(id: "textExtractor", name: "Text Extractor",
                    summary: "OCR any region of the screen straight to the clipboard.",
                    iconSystemName: "text.viewfinder")

        hotkeys.register(keyCode: KeyCode.e, modifiers: [.maskControl, .maskAlternate]) { [weak self] in
            self?.captureAndExtract()
        }
    }

    override func start() { hotkeys.start() }
    override func stop() { hotkeys.stop() }

    override func makeSettingsView() -> AnyView {
        AnyView(TextExtractorSettingsView())
    }

    private func captureAndExtract() {
        ScreenRegionCapture.captureInteractive { imageURL in
            guard let imageURL else { return } // user cancelled the selection
            TextOCR.recognizeText(in: imageURL) { text in
                try? FileManager.default.removeItem(at: imageURL)
                let point = NSEvent.mouseLocation
                DispatchQueue.main.async {
                    guard let text, !text.isEmpty else {
                        StatusFlash.show(text: "No text found", near: point, color: .systemOrange)
                        return
                    }
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(text, forType: .string)
                    StatusFlash.show(text: "Copied extracted text", near: point, color: .systemGreen)
                }
            }
        }
    }
}
