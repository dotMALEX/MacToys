import SwiftUI

struct FileLocksmithSettingsView: View {
    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Check what's holding the Finder selection open")
                    Spacer()
                    Text("⌃⌥L").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Select a file or folder in Finder, then press the shortcut. The first time you use this, macOS will ask for permission for MacToys to control Finder.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Notes") {
                Text("There's no Finder right-click integration — macOS Finder extensions require a full Xcode project, which this app doesn't use. This works the same way as MacToys' other shortcut-triggered tools instead.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
