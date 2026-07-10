import SwiftUI

final class AdvancedPasteModule: BaseModule, ObservableObject {
    private static let keychainService = "com.mactoys.advancedpaste"
    private static let keychainAccount = "anthropic-api-key"

    private let hotkeys = HotkeyManager()
    private var menuController: AdvancedPasteMenuController?
    let historyStore = ClipboardHistoryStore()

    @Published var apiKeyConfigured: Bool
    @Published var aiModel: ClaudeModel {
        didSet {
            UserDefaults.standard.set(aiModel.rawValue, forKey: "advancedPaste.model")
        }
    }

    var apiKey: String? {
        KeychainStore.load(service: Self.keychainService, account: Self.keychainAccount)
    }

    init() {
        let saved = UserDefaults.standard.string(forKey: "advancedPaste.model")
        aiModel = saved.flatMap(ClaudeModel.init(rawValue:)) ?? .opus
        apiKeyConfigured = KeychainStore.load(service: Self.keychainService, account: Self.keychainAccount) != nil

        super.init(id: "advancedPaste", name: "Advanced Paste",
                    summary: "Paste your clipboard reformatted — plain text, case conversions, JSON, lists, or a free-form AI rewrite.",
                    iconSystemName: "doc.on.clipboard")

        hotkeys.register(keyCode: KeyCode.v, modifiers: [.maskCommand, .maskShift]) { [weak self] in
            self?.showMenu()
        }
    }

    override func start() {
        hotkeys.start()
        historyStore.start()
    }
    override func stop() {
        hotkeys.stop()
        historyStore.stop()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(AdvancedPasteSettingsView(module: self))
    }

    func saveAPIKey(_ key: String) {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            KeychainStore.delete(service: Self.keychainService, account: Self.keychainAccount)
        } else {
            KeychainStore.save(service: Self.keychainService, account: Self.keychainAccount, value: trimmed)
        }
        apiKeyConfigured = KeychainStore.load(service: Self.keychainService, account: Self.keychainAccount) != nil
    }

    private func showMenu() {
        if menuController == nil {
            menuController = AdvancedPasteMenuController(module: self)
        }
        menuController?.show()
    }
}
