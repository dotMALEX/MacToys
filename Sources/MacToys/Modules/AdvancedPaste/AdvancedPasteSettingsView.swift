import SwiftUI

struct AdvancedPasteSettingsView: View {
    @ObservedObject var module: AdvancedPasteModule
    @State private var apiKeyField: String = ""

    var body: some View {
        Form {
            Section("Keyboard shortcut") {
                HStack {
                    Text("Open Advanced Paste")
                    Spacer()
                    Text("⌘⇧V").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Copy some text, press the shortcut, then pick a format — or press 1–9 for the numbered options.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("AI rewrite") {
                HStack {
                    Image(systemName: module.apiKeyConfigured ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(module.apiKeyConfigured ? .green : .orange)
                    Text(module.apiKeyConfigured ? "API key saved in Keychain" : "No API key configured")
                }
                SecureField("Anthropic API key", text: $apiKeyField)
                HStack {
                    Button("Save") {
                        module.saveAPIKey(apiKeyField)
                        apiKeyField = ""
                    }
                    .disabled(apiKeyField.trimmingCharacters(in: .whitespaces).isEmpty)
                    Button("Remove", role: .destructive) {
                        module.saveAPIKey("")
                    }
                    .disabled(!module.apiKeyConfigured)
                }
                Picker("Model", selection: $module.aiModel) {
                    ForEach(ClaudeModel.allCases) { Text($0.displayName).tag($0) }
                }
                Text("Stored in your login Keychain, never in UserDefaults. Used only when you type an AI rewrite instruction in the paste panel.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
