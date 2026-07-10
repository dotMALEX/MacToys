import AppKit
import SwiftUI

final class ColorPickerModule: BaseModule, ObservableObject {
    private let hotkeys = HotkeyManager()
    @Published private(set) var recentColors: [PickedColor] = []

    init() {
        super.init(id: "colorPicker", name: "Color Picker",
                    summary: "A system-wide eyedropper to sample colors from anywhere on screen.",
                    iconSystemName: "eyedropper")

        hotkeys.register(keyCode: KeyCode.p, modifiers: [.maskControl, .maskAlternate]) { [weak self] in
            self?.pickColor()
        }
    }

    override func start() { hotkeys.start() }
    override func stop() { hotkeys.stop() }

    override func makeSettingsView() -> AnyView {
        AnyView(ColorPickerSettingsView(module: self))
    }

    func copyAgain(_ picked: PickedColor) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(picked.hex, forType: .string)
    }

    private func pickColor() {
        NSColorSampler().show { [weak self] color in
            guard let self, let color, let rgb = color.usingColorSpace(.deviceRGB) else { return }

            let red = Int((rgb.redComponent * 255).rounded())
            let green = Int((rgb.greenComponent * 255).rounded())
            let blue = Int((rgb.blueComponent * 255).rounded())
            let hex = String(format: "#%02X%02X%02X", red, green, blue)

            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(hex, forType: .string)

            recentColors.insert(PickedColor(hex: hex, red: red, green: green, blue: blue), at: 0)
            if recentColors.count > 20 {
                recentColors.removeLast(recentColors.count - 20)
            }

            ColorSwatchOverlay.flash(color: color, hex: hex, near: NSEvent.mouseLocation)
        }
    }
}
