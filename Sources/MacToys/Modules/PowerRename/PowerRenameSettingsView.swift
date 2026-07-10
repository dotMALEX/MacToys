import SwiftUI

struct PowerRenameSettingsView: View {
    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Bulk rename selected files")
                    Spacer()
                    Text("⌃⌥M").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Select files in Finder, press the shortcut, then type a search/replace pattern (plain text or regex) and preview the new names before applying.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
