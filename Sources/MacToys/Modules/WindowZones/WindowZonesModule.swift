import SwiftUI

final class WindowZonesModule: BaseModule, ObservableObject {
    private let dragController = DragZoneController()
    private let hotkeys = HotkeyManager()

    @Published var layout: ZoneLayout {
        didSet {
            dragController.layout = layout
            UserDefaults.standard.set(layout.rawValue, forKey: "windowZones.layout")
        }
    }

    init() {
        let saved = UserDefaults.standard.string(forKey: "windowZones.layout")
        layout = saved.flatMap(ZoneLayout.init(rawValue:)) ?? .quarters

        super.init(id: "windowZones", name: "Window Zones",
                    summary: "Hold ⌥ Option and drag a window to snap it into a zone, or use keyboard shortcuts.",
                    iconSystemName: "rectangle.split.2x2")

        dragController.layout = layout
        registerHotkeys()
    }

    override func start() {
        dragController.start()
        hotkeys.start()
    }

    override func stop() {
        dragController.stop()
        hotkeys.stop()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(WindowZonesSettingsView(module: self))
    }

    private func registerHotkeys() {
        hotkeys.register(keyCode: KeyCode.leftArrow, modifiers: [.maskControl, .maskAlternate]) { WindowSnapper.snap(.leftHalf) }
        hotkeys.register(keyCode: KeyCode.rightArrow, modifiers: [.maskControl, .maskAlternate]) { WindowSnapper.snap(.rightHalf) }
        hotkeys.register(keyCode: KeyCode.upArrow, modifiers: [.maskControl, .maskAlternate]) { WindowSnapper.snap(.maximize) }
        hotkeys.register(keyCode: KeyCode.downArrow, modifiers: [.maskControl, .maskAlternate]) { WindowSnapper.snap(.center) }
        hotkeys.register(keyCode: KeyCode.u, modifiers: [.maskControl, .maskAlternate]) { WindowSnapper.snap(.topLeft) }
        hotkeys.register(keyCode: KeyCode.i, modifiers: [.maskControl, .maskAlternate]) { WindowSnapper.snap(.topRight) }
        hotkeys.register(keyCode: KeyCode.j, modifiers: [.maskControl, .maskAlternate]) { WindowSnapper.snap(.bottomLeft) }
        hotkeys.register(keyCode: KeyCode.k, modifiers: [.maskControl, .maskAlternate]) { WindowSnapper.snap(.bottomRight) }
    }
}
