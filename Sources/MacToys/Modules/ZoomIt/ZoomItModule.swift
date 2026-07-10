import AppKit
import SwiftUI

final class ZoomItModule: BaseModule {
    private let hotkeys = HotkeyManager()
    private var window: ZoomOverlayWindow?

    init() {
        super.init(id: "zoomIt", name: "ZoomIt",
                    summary: "Freeze-frame screen zoom with click-to-pan and simple red-ink annotation.",
                    iconSystemName: "plus.magnifyingglass")

        hotkeys.register(keyCode: KeyCode.z, modifiers: [.maskControl, .maskAlternate]) { [weak self] in
            self?.toggle()
        }
    }

    override func start() { hotkeys.start() }

    override func stop() {
        hotkeys.stop()
        closeOverlay()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(ZoomItSettingsView())
    }

    private func toggle() {
        if window != nil {
            closeOverlay()
            return
        }
        guard NSScreen.main != nil else { return }
        guard Permissions.requestScreenRecordingIfNeeded() else { return }

        let cursorLocation = NSEvent.mouseLocation
        Task {
            guard let image = await FullScreenCapture.captureMainDisplay() else { return }
            await MainActor.run {
                guard let screen = NSScreen.main else { return }
                showOverlay(image: image, screen: screen, cursorLocation: cursorLocation)
            }
        }
    }

    private func showOverlay(image: CGImage, screen: NSScreen, cursorLocation: NSPoint) {
        NSApp.activate(ignoringOtherApps: true)
        window = ZoomOverlayWindow.present(image: image, screen: screen, cursorLocation: cursorLocation) { [weak self] in
            self?.closeOverlay()
        }
    }

    private func closeOverlay() {
        window?.orderOut(nil)
        window = nil
    }
}
