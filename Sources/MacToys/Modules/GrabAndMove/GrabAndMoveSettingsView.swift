import SwiftUI

struct GrabAndMoveSettingsView: View {
    var body: some View {
        Form {
            Section("How it works") {
                HStack {
                    Text("Move a window")
                    Spacer()
                    Text("⌃⌘ + drag (left button)").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                HStack {
                    Text("Resize a window")
                    Spacer()
                    Text("⌃⌘ + drag (right button)").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
                Text("Works anywhere inside the window, not just the title bar. Uses a different modifier than Window Zones' ⌥+drag on purpose, so the two don't collide.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("Since the app underneath still receives the raw click, an occasional stray click or selection can happen alongside the move — a known trade-off of doing this without a system-level drag API.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
