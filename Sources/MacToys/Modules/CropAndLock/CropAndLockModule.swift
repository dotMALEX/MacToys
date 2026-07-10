import AppKit
import SwiftUI

final class CropAndLockModule: BaseModule {
    private let hotkeys = HotkeyManager()
    private var activeSessions: [CropAndLockWindowController] = []

    init() {
        super.init(id: "cropAndLock", name: "Crop And Lock",
                    summary: "Create a live, resizable thumbnail preview of the focused window.",
                    iconSystemName: "crop")

        hotkeys.register(keyCode: KeyCode.c, modifiers: [.maskControl, .maskAlternate]) { [weak self] in
            self?.createThumbnail()
        }
    }

    override func start() { hotkeys.start() }

    override func stop() {
        hotkeys.stop()
        for session in activeSessions { session.closeThumbnail() }
        activeSessions.removeAll()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(CropAndLockSettingsView())
    }

    private func createThumbnail() {
        guard Permissions.requestScreenRecordingIfNeeded() else { return }

        guard let window = AXWindowHelper.focusedWindow(),
              let windowID = AXWindowIDBridge.windowID(for: window) else {
            return
        }

        let title = AXWindowHelper.title(of: window) ?? NSWorkspace.shared.frontmostApplication?.localizedName ?? "Window"
        let sourceSize = AXWindowHelper.frame(of: window)?.size ?? CGSize(width: 1280, height: 800)
        let maxDimension: CGFloat = 360
        let scale = min(maxDimension / sourceSize.width, maxDimension / sourceSize.height, 1)
        let thumbSize = CGSize(width: max(sourceSize.width * scale, 160), height: max(sourceSize.height * scale, 120))

        let controller = CropAndLockWindowController(windowID: windowID, title: title, initialSize: thumbSize)
        controller.onClose = { [weak self, weak controller] in
            guard let controller else { return }
            self?.activeSessions.removeAll { $0 === controller }
        }
        activeSessions.append(controller)
        controller.showWindow(nil)
    }
}
