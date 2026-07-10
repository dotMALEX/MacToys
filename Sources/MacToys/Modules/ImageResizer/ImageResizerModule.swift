import AppKit
import SwiftUI

final class ImageResizerModule: BaseModule, ObservableObject {
    private let hotkeys = HotkeyManager()
    @Published var maxDimension: Double {
        didSet { UserDefaults.standard.set(maxDimension, forKey: "imageResizer.maxDimension") }
    }

    private static let imageExtensions: Set<String> = ["jpg", "jpeg", "png", "gif", "tiff", "tif", "bmp", "heic", "webp"]

    init() {
        let saved = UserDefaults.standard.double(forKey: "imageResizer.maxDimension")
        maxDimension = saved > 0 ? saved : 1920

        super.init(id: "imageResizer", name: "Image Resizer",
                    summary: "Batch-resize images selected in Finder.",
                    iconSystemName: "photo")

        hotkeys.register(keyCode: KeyCode.r, modifiers: [.maskControl, .maskAlternate]) { [weak self] in
            self?.resizeSelection()
        }
    }

    override func start() { hotkeys.start() }
    override func stop() { hotkeys.stop() }

    override func makeSettingsView() -> AnyView {
        AnyView(ImageResizerSettingsView(module: self))
    }

    private func resizeSelection() {
        let point = NSEvent.mouseLocation
        switch FinderSelectionQuery.selectedPaths() {
        case .paths(let paths):
            let imagePaths = paths.filter { Self.imageExtensions.contains(URL(fileURLWithPath: $0).pathExtension.lowercased()) }
            guard !imagePaths.isEmpty else {
                StatusFlash.show(text: "No images selected", near: point, color: .systemOrange)
                return
            }
            let maxDimension = CGFloat(self.maxDimension)
            DispatchQueue.global(qos: .userInitiated).async {
                var succeeded = 0
                for path in imagePaths where ImageResizeEngine.resize(path: path, maxDimension: maxDimension) {
                    succeeded += 1
                }
                DispatchQueue.main.async {
                    StatusFlash.show(
                        text: "Resized \(succeeded)/\(imagePaths.count) image(s)",
                        near: point,
                        color: succeeded > 0 ? .systemGreen : .systemRed
                    )
                }
            }
        case .noSelection:
            StatusFlash.show(text: "No files selected in Finder", near: point, color: .systemOrange)
        case .notAuthorized:
            StatusFlash.show(text: "Not authorized to control Finder", near: point, color: .systemRed)
        case .otherError(let message):
            StatusFlash.show(text: message, near: point, color: .systemRed)
        }
    }
}
