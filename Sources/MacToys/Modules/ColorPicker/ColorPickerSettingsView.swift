import AppKit
import SwiftUI

struct ColorPickerSettingsView: View {
    @ObservedObject var module: ColorPickerModule

    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Pick a color from anywhere on screen")
                    Spacer()
                    Text("⌃⌥P").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Uses the system eyedropper. Copies the hex code to your clipboard and shows a brief confirmation near your cursor.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Recent colors") {
                if module.recentColors.isEmpty {
                    Text("No colors picked yet.").foregroundStyle(.secondary)
                } else {
                    ForEach(module.recentColors) { picked in
                        HStack {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(red: Double(picked.red) / 255, green: Double(picked.green) / 255, blue: Double(picked.blue) / 255))
                                .frame(width: 20, height: 20)
                                .overlay(RoundedRectangle(cornerRadius: 4).stroke(.secondary.opacity(0.3)))
                            Text(picked.hex).font(.system(.body, design: .monospaced))
                            Spacer()
                            Button("Copy") { module.copyAgain(picked) }
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}
