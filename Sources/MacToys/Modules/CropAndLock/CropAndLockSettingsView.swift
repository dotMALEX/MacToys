import SwiftUI

struct CropAndLockSettingsView: View {
    @State private var granted = Permissions.hasScreenRecordingAccess()

    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Create a live thumbnail of the focused window")
                    Spacer()
                    Text("⌃⌥C").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Opens a small floating preview that stays live-updated. Not interactive — macOS has no way to forward clicks into another app's window content. Close the preview like any other window when you're done.")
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
