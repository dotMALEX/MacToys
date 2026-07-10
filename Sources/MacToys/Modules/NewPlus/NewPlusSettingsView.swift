import AppKit
import SwiftUI

struct NewPlusSettingsView: View {
    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Create from template")
                    Spacer()
                    Text("⌃⌥N").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Shows a menu of your templates and copies the one you pick into the frontmost Finder window's folder.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Templates") {
                Text("Add or remove templates by putting files and folders in this folder:")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("Open Templates Folder") {
                    NSWorkspace.shared.open(NewPlusModule.templatesDirectory)
                }
            }
        }
        .formStyle(.grouped)
    }
}
