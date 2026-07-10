import SwiftUI
import ApplicationServices

struct WindowZonesSettingsView: View {
    @ObservedObject var module: WindowZonesModule
    @State private var trusted = AXIsProcessTrusted()
    @State private var inputMonitoringGranted = Permissions.hasInputMonitoringAccess()

    var body: some View {
        Form {
            Section("Drag to snap") {
                Text("Hold ⌥ Option while dragging any window to reveal zones, then release over one to snap it there.")
                    .foregroundStyle(.secondary)
                Picker("Zone layout", selection: $module.layout) {
                    ForEach(ZoneLayout.allCases) { Text($0.displayName).tag($0) }
                }
            }

            Section("Keyboard shortcuts") {
                shortcutRow("⌃⌥ ←", "Left half")
                shortcutRow("⌃⌥ →", "Right half")
                shortcutRow("⌃⌥ ↑", "Maximize")
                shortcutRow("⌃⌥ ↓", "Center")
                shortcutRow("⌃⌥ U / I / J / K", "Top-left / top-right / bottom-left / bottom-right quarter")
            }

            Section("Permissions") {
                HStack {
                    Image(systemName: trusted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(trusted ? .green : .orange)
                    Text(trusted ? "Accessibility granted (needed for drag-to-snap)" : "Accessibility required (needed for drag-to-snap)")
                    Spacer()
                    Button("Open Settings…") {
                        Permissions.openAccessibilitySettings()
                    }
                }
                HStack {
                    Image(systemName: inputMonitoringGranted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                        .foregroundStyle(inputMonitoringGranted ? .green : .orange)
                    Text(inputMonitoringGranted ? "Input Monitoring granted (needed for keyboard shortcuts)" : "Input Monitoring required (needed for keyboard shortcuts)")
                    Spacer()
                    Button("Open Settings…") {
                        Permissions.openInputMonitoringSettings()
                    }
                }
            }
        }
        .formStyle(.grouped)
        .onAppear {
            trusted = AXIsProcessTrusted()
            inputMonitoringGranted = Permissions.hasInputMonitoringAccess()
        }
    }

    private func shortcutRow(_ keys: String, _ label: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(keys).font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
        }
    }
}
