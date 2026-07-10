import AppKit
import SwiftUI

final class WorkspacesModule: BaseModule, ObservableObject {
    private let hotkeys = HotkeyManager()

    @Published var workspaces: [Workspace] {
        didSet { persist() }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: "workspaces.list"),
           let decoded = try? JSONDecoder().decode([Workspace].self, from: data) {
            workspaces = decoded
        } else {
            workspaces = []
        }

        super.init(id: "workspaces", name: "Workspaces",
                    summary: "Launch a set of apps into saved window positions with one click.",
                    iconSystemName: "square.grid.3x3")

        hotkeys.register(keyCode: KeyCode.w, modifiers: [.maskControl, .maskAlternate]) { [weak self] in
            self?.showMenu()
        }
    }

    override func start() { hotkeys.start() }
    override func stop() { hotkeys.stop() }

    override func makeSettingsView() -> AnyView {
        AnyView(WorkspacesSettingsView(module: self))
    }

    func saveCurrentLayout(name: String) {
        workspaces.append(Workspace(name: name, apps: WorkspaceCapture.captureCurrentLayout()))
    }

    func deleteWorkspace(id: UUID) {
        workspaces.removeAll { $0.id == id }
    }

    func launch(_ workspace: Workspace) {
        WorkspaceLauncher.launch(workspace)
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(workspaces) else { return }
        UserDefaults.standard.set(data, forKey: "workspaces.list")
    }

    private func showMenu() {
        let point = NSEvent.mouseLocation
        guard !workspaces.isEmpty else {
            StatusFlash.show(text: "No workspaces saved yet", near: point, color: .systemOrange)
            return
        }
        let menu = NSMenu()
        for workspace in workspaces {
            let item = NSMenuItem(title: "Launch \"\(workspace.name)\"", action: #selector(launchSelected(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = workspace
            menu.addItem(item)
        }
        menu.popUp(positioning: nil, at: point, in: nil)
    }

    @objc private func launchSelected(_ sender: NSMenuItem) {
        guard let workspace = sender.representedObject as? Workspace else { return }
        launch(workspace)
    }
}
