import SwiftUI

struct ImageResizerSettingsView: View {
    @ObservedObject var module: ImageResizerModule

    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Resize selected images")
                    Spacer()
                    Text("⌃⌥R").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Select one or more images in Finder, then press the shortcut. Resized copies are saved alongside the originals as \"name (resized).ext\" — originals are never overwritten.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Size") {
                Stepper(value: $module.maxDimension, in: 100...4000, step: 100) {
                    Text("Max dimension: \(Int(module.maxDimension))px")
                }
            }
        }
        .formStyle(.grouped)
    }
}
