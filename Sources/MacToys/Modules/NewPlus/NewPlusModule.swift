import AppKit
import SwiftUI

private struct TemplateSelection {
    let template: URL
    let targetFolder: String
}

final class NewPlusModule: BaseModule {
    private let hotkeys = HotkeyManager()

    static var templatesDirectory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return base.appendingPathComponent("MacToys/Templates", isDirectory: true)
    }

    init() {
        super.init(id: "newPlus", name: "New+",
                    summary: "Create files and folders in Finder from your own template set.",
                    iconSystemName: "doc.badge.plus")

        ensureTemplatesDirectory()

        hotkeys.register(keyCode: KeyCode.n, modifiers: [.maskControl, .maskAlternate]) { [weak self] in
            self?.showTemplateMenu()
        }
    }

    override func start() { hotkeys.start() }
    override func stop() { hotkeys.stop() }

    override func makeSettingsView() -> AnyView {
        AnyView(NewPlusSettingsView())
    }

    private func ensureTemplatesDirectory() {
        let directory = Self.templatesDirectory
        guard !FileManager.default.fileExists(atPath: directory.path) else { return }
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try? "".write(to: directory.appendingPathComponent("Untitled Text.txt"), atomically: true, encoding: .utf8)
        try? "# Untitled\n".write(to: directory.appendingPathComponent("Untitled Markdown.md"), atomically: true, encoding: .utf8)
    }

    private func showTemplateMenu() {
        let point = NSEvent.mouseLocation
        let templates = (try? FileManager.default.contentsOfDirectory(at: Self.templatesDirectory, includingPropertiesForKeys: nil))?
            .sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending } ?? []

        guard !templates.isEmpty else {
            StatusFlash.show(text: "No templates yet — add some in MacToys settings", near: point, color: .systemOrange)
            return
        }

        switch FinderSelectionQuery.frontmostFolderPath() {
        case .path(let folder):
            presentMenu(templates: templates, targetFolder: folder, at: point)
        case .unavailable:
            StatusFlash.show(text: "No Finder window open", near: point, color: .systemOrange)
        case .notAuthorized:
            StatusFlash.show(text: "Not authorized to control Finder", near: point, color: .systemRed)
        case .otherError(let message):
            StatusFlash.show(text: message, near: point, color: .systemRed)
        }
    }

    private func presentMenu(templates: [URL], targetFolder: String, at point: CGPoint) {
        let menu = NSMenu()
        for template in templates {
            let item = NSMenuItem(title: template.lastPathComponent, action: #selector(templateSelected(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = TemplateSelection(template: template, targetFolder: targetFolder)
            menu.addItem(item)
        }
        menu.popUp(positioning: nil, at: point, in: nil)
    }

    @objc private func templateSelected(_ sender: NSMenuItem) {
        guard let selection = sender.representedObject as? TemplateSelection else { return }
        let point = NSEvent.mouseLocation
        do {
            let destination = try TemplateInstaller.copy(template: selection.template, into: selection.targetFolder)
            StatusFlash.show(text: "Created \(destination.lastPathComponent)", near: point, color: .systemGreen)
        } catch {
            StatusFlash.show(text: "Failed: \(error.localizedDescription)", near: point, color: .systemRed)
        }
    }
}
