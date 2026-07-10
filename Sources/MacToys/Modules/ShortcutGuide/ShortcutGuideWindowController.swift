import AppKit
import SwiftUI

private struct ShortcutGuideView: View {
    let shortcuts: [MenuShortcut]
    @State private var query = ""

    private var filtered: [MenuShortcut] {
        query.isEmpty ? shortcuts : shortcuts.filter { $0.path.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TextField("Filter…", text: $query)
                .textFieldStyle(.roundedBorder)
                .padding([.horizontal, .top])

            if filtered.isEmpty {
                Text("No shortcuts found.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(filtered) { item in
                    HStack {
                        Text(item.path).lineLimit(1)
                        Spacer()
                        Text(item.shortcut).font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .frame(minWidth: 380, minHeight: 420)
    }
}

final class ShortcutGuideWindowController: NSWindowController {
    convenience init(appName: String, shortcuts: [MenuShortcut]) {
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 420, height: 500),
                             styleMask: [.titled, .closable, .resizable, .utilityWindow],
                             backing: .buffered,
                             defer: false)
        panel.title = "Shortcuts — \(appName)"
        panel.level = .floating
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        self.init(window: panel)
        panel.contentView = NSHostingView(rootView: ShortcutGuideView(shortcuts: shortcuts))
    }
}
