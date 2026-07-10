import CoreGraphics
import SwiftUI

struct KeyRemap: Identifiable, Codable, Equatable {
    let id: UUID
    var from: CGKeyCode
    var to: CGKeyCode

    init(id: UUID = UUID(), from: CGKeyCode, to: CGKeyCode) {
        self.id = id
        self.from = from
        self.to = to
    }
}

final class KeyboardManagerModule: BaseModule, ObservableObject {
    private let engine = KeyRemapEngine()

    @Published var remaps: [KeyRemap] {
        didSet {
            persist()
            applyMappings()
        }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: "keyboardManager.remaps"),
           let decoded = try? JSONDecoder().decode([KeyRemap].self, from: data) {
            remaps = decoded
        } else {
            remaps = []
        }

        super.init(id: "keyboardManager", name: "Keyboard Manager",
                    summary: "Remap keys system-wide.",
                    iconSystemName: "keyboard")

        applyMappings()
    }

    override func start() { engine.start() }
    override func stop() { engine.stop() }

    override func makeSettingsView() -> AnyView {
        AnyView(KeyboardManagerSettingsView(module: self))
    }

    func addRemap(from: CGKeyCode, to: CGKeyCode) {
        guard from != to else { return }
        remaps.append(KeyRemap(from: from, to: to))
    }

    func removeRemap(id: UUID) {
        remaps.removeAll { $0.id == id }
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(remaps) else { return }
        UserDefaults.standard.set(data, forKey: "keyboardManager.remaps")
    }

    private func applyMappings() {
        var table: [CGKeyCode: CGKeyCode] = [:]
        for remap in remaps { table[remap.from] = remap.to }
        engine.mappings = table
    }
}
