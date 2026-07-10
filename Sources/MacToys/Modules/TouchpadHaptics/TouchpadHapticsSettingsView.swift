import SwiftUI

struct TouchpadHapticsSettingsView: View {
    @ObservedObject var module: TouchpadHapticsModule

    var body: some View {
        Form {
            Section("Sensitivity") {
                Picker("Scroll sensitivity", selection: $module.scrollSensitivity) {
                    ForEach(HapticMonitor.Sensitivity.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                Picker("Zoom sensitivity", selection: $module.zoomSensitivity) {
                    ForEach(HapticMonitor.Sensitivity.allCases, id: \.self) { Text($0.label).tag($0) }
                }
            }
            Section("Feedback") {
                Picker("Feedback level", selection: $module.feedbackLevel) {
                    ForEach(HapticMonitor.FeedbackLevel.allCases, id: \.self) { Text($0.label).tag($0) }
                }
                Text("macOS only exposes three discrete Taptic patterns — there's no true continuous intensity control.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
