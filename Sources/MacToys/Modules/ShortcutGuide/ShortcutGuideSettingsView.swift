import SwiftUI

struct ShortcutGuideSettingsView: View {
    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Show shortcuts for the frontmost app")
                    Spacer()
                    Text("⌃⌥G").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Reads the frontmost app's own menu bar via Accessibility, so it always matches what that app actually supports. Only shortcuts with a plain letter/number key are shown — special-key-only shortcuts (like arrow keys) aren't covered.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
