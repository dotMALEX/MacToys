import AppKit

/// Builds and pops up the Advanced Paste menu when the hotkey fires. This is
/// a plain NSMenu rather than a custom window so Clipboard History can be a
/// real hover-to-reveal submenu (like Finder's "Open With"), and AI Rewrite
/// rides in a custom-view menu item hosting a text field.
final class AdvancedPasteMenuController: NSObject {
    private let module: AdvancedPasteModule
    private var currentText: String?
    private var targetApp: NSRunningApplication?
    private weak var activeMenu: NSMenu?

    private weak var aiField: NSTextField?
    private weak var aiButton: NSButton?
    private weak var aiStatusLabel: NSTextField?

    init(module: AdvancedPasteModule) {
        self.module = module
    }

    func show() {
        targetApp = NSWorkspace.shared.frontmostApplication
        currentText = NSPasteboard.general.string(forType: .string)

        let menu = buildMenu()
        activeMenu = menu
        menu.popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil)
    }

    // MARK: - Menu construction

    private func buildMenu() -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false

        addHeader("Paste As", to: menu)

        if let text = currentText, !text.isEmpty {
            addAction("Plain Text", key: "1", to: menu) { TextTransforms.plainText(text) }
            addAction("Trim Whitespace", key: "2", to: menu) { TextTransforms.trimmed(text) }
            addAction("UPPERCASE", key: "3", to: menu) { TextTransforms.uppercase(text) }
            addAction("lowercase", key: "4", to: menu) { TextTransforms.lowercase(text) }
            addAction("Title Case", key: "5", to: menu) { TextTransforms.titleCase(text) }
            addAction("Single Line", key: "6", to: menu) { TextTransforms.singleLine(text) }
            addAction("Bulleted List", key: "7", to: menu) { TextTransforms.bulletedList(text) }
            if let pretty = TextTransforms.prettyJSON(text) {
                addAction("Pretty JSON", key: "8", to: menu) { pretty }
            }
        } else {
            let empty = NSMenuItem(title: "Clipboard has no text to paste", action: nil, keyEquivalent: "")
            empty.isEnabled = false
            menu.addItem(empty)
        }

        menu.addItem(.separator())
        menu.addItem(buildHistoryItem())

        menu.addItem(.separator())
        menu.addItem(buildAIItem())

        return menu
    }

    private func addHeader(_ title: String, to menu: NSMenu) {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.isEnabled = false
        menu.addItem(item)
    }

    private func addAction(_ title: String, key: String, to menu: NSMenu, produce: @escaping () -> String) {
        let item = NSMenuItem(title: title, action: #selector(actionTapped(_:)), keyEquivalent: key)
        item.target = self
        item.representedObject = produce
        menu.addItem(item)
    }

    /// All copies and cuts captured since the module was enabled, most
    /// recent first, up to the last 20 — including the current clipboard
    /// contents, unfiltered.
    private func buildHistoryItem() -> NSMenuItem {
        let item = NSMenuItem(title: "Clipboard History", action: nil, keyEquivalent: "")
        let submenu = NSMenu()
        let items = module.historyStore.items

        if items.isEmpty {
            let empty = NSMenuItem(title: "No history yet", action: nil, keyEquivalent: "")
            empty.isEnabled = false
            submenu.addItem(empty)
        } else {
            for entry in items.prefix(20) {
                let flattened = entry.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespaces)
                let preview = flattened.isEmpty ? "(empty)" : (flattened.count > 60 ? String(flattened.prefix(60)) + "…" : flattened)
                let historyItem = NSMenuItem(title: preview, action: #selector(actionTapped(_:)), keyEquivalent: "")
                historyItem.target = self
                historyItem.representedObject = { entry }
                submenu.addItem(historyItem)
            }
        }

        item.submenu = submenu
        return item
    }

    private func buildAIItem() -> NSMenuItem {
        let item = NSMenuItem()
        item.view = makeAIView()
        return item
    }

    private func makeAIView() -> NSView {
        let width: CGFloat = 280
        let container = NSView(frame: NSRect(x: 0, y: 0, width: width, height: 96))

        let heading = NSTextField(labelWithString: "AI Rewrite")
        heading.font = NSFont.boldSystemFont(ofSize: 12)
        heading.frame = NSRect(x: 14, y: 74, width: width - 28, height: 16)
        container.addSubview(heading)

        let field = NSTextField(string: "")
        field.placeholderString = "e.g. summarize this, translate to French…"
        field.frame = NSRect(x: 14, y: 48, width: width - 28, height: 22)
        field.target = self
        field.action = #selector(aiGoTapped)
        aiField = field
        container.addSubview(field)

        let button = NSButton(title: "Rewrite with AI", target: self, action: #selector(aiGoTapped))
        button.bezelStyle = .rounded
        button.frame = NSRect(x: 14, y: 20, width: width - 28, height: 24)
        aiButton = button
        container.addSubview(button)

        let status = NSTextField(labelWithString: "")
        status.font = NSFont.systemFont(ofSize: 10)
        status.textColor = .secondaryLabelColor
        status.frame = NSRect(x: 14, y: 2, width: width - 28, height: 14)
        aiStatusLabel = status
        container.addSubview(status)

        return container
    }

    // MARK: - Actions

    @objc private func actionTapped(_ sender: NSMenuItem) {
        guard let produce = sender.representedObject as? () -> String else { return }
        commit(produce())
    }

    @objc private func aiGoTapped() {
        guard let text = currentText, let aiField, let aiButton, let aiStatusLabel else { return }
        let instruction = aiField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !instruction.isEmpty else { return }

        guard let apiKey = module.apiKey, !apiKey.isEmpty else {
            aiStatusLabel.stringValue = "Add an Anthropic API key in Advanced Paste settings first."
            aiStatusLabel.textColor = .systemOrange
            return
        }

        aiButton.isEnabled = false
        aiStatusLabel.stringValue = "Asking Claude…"
        aiStatusLabel.textColor = .secondaryLabelColor

        let model = module.aiModel
        Task { [weak self] in
            guard let self else { return }
            do {
                let result = try await ClaudeAPIClient.transform(text: text, instruction: instruction, apiKey: apiKey, model: model)
                await MainActor.run {
                    self.activeMenu?.cancelTracking()
                    self.commit(result)
                }
            } catch {
                await MainActor.run {
                    aiButton.isEnabled = true
                    aiStatusLabel.stringValue = error.localizedDescription
                    aiStatusLabel.textColor = .systemRed
                }
            }
        }
    }

    private func commit(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        activeMenu?.cancelTracking()
        targetApp?.activate(options: [])
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            KeystrokeSynthesizer.sendCommandV()
        }
    }
}
