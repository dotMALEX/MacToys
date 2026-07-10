import SwiftUI

struct ZoomItSettingsView: View {
    @State private var granted = Permissions.hasScreenRecordingAccess()

    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Freeze the screen and zoom in")
                    Spacer()
                    Text("⌃⌥Z").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Captures a still image of the screen, like the real ZoomIt on Windows — it doesn't follow live changes. Once frozen: scroll to zoom, click to re-center, click-and-drag to draw in red. Press Escape or the shortcut again to close.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Permission") {
                HStack {
                    Image(systemName: granted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(granted ? .green : .orange)
                    Text(granted ? "Screen Recording granted" : "Screen Recording required")
                    Spacer()
                    Button("Open Settings…") {
                        Permissions.openScreenRecordingSettings()
                    }
                }
            }
        }
        .formStyle(.grouped)
        .onAppear { granted = Permissions.hasScreenRecordingAccess() }
    }
}
