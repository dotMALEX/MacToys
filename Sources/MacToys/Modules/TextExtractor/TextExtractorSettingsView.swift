import SwiftUI

struct TextExtractorSettingsView: View {
    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Extract text from a screen region")
                    Spacer()
                    Text("⌃⌥E").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Drag to select any part of the screen (Escape to cancel), and the recognized text is copied to your clipboard.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
