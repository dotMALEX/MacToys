import SwiftUI

struct CommandPaletteSettingsView: View {
    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Open Command Palette")
                    Spacer()
                    Text("⌥Space").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Type to search installed apps and MacToys commands. Use ↑/↓ to navigate, Return to open, Escape to dismiss.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Sources") {
                Label("Installed applications (/Applications, /System/Applications, and your home folder's Applications)", systemImage: "app.badge")
                Label("A couple of built-in MacToys commands (open settings, quit)", systemImage: "command.square")
            }
        }
        .formStyle(.grouped)
    }
}
