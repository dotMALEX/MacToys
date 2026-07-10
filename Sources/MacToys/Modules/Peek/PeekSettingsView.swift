import SwiftUI

struct PeekSettingsView: View {
    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Preview the Finder selection")
                    Spacer()
                    Text("⌃⌥Q").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Wraps macOS's built-in Quick Look — the same preview Space already triggers in Finder — so it's reachable from MacToys too.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
