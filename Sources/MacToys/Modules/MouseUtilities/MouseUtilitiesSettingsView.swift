import SwiftUI

struct MouseUtilitiesSettingsView: View {
    var body: some View {
        Form {
            Section("Find My Mouse") {
                Text("Tap the Control key twice quickly (without any other key) to flash a ring around your cursor.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("The rest of PowerToys' Mouse Utilities (highlighter, jump-to-click, crosshairs) is scoped out for now — this covers the most commonly used piece.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
