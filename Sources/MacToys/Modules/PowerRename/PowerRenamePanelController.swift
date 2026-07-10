import AppKit
import SwiftUI

final class PowerRenameViewModel: ObservableObject {
    @Published var search: String = "" { didSet { recompute() } }
    @Published var replace: String = "" { didSet { recompute() } }
    @Published var useRegex: Bool = false { didSet { recompute() } }
    @Published var items: [RenamePreviewItem] = []
    @Published var statusMessage: String?

    func load(paths: [String]) {
        items = paths.map { RenamePreviewItem(originalPath: $0, newName: URL(fileURLWithPath: $0).lastPathComponent) }
        search = ""
        replace = ""
        statusMessage = nil
    }

    private func recompute() {
        for index in items.indices {
            let original = URL(fileURLWithPath: items[index].originalPath).lastPathComponent
            items[index].newName = RenameEngine.computeNewName(original: original, search: search, replace: replace, useRegex: useRegex)
        }
    }

    func applyRename() {
        let (succeeded, failed) = RenameEngine.performRename(items)
        statusMessage = failed == 0 ? "Renamed \(succeeded) file(s)." : "Renamed \(succeeded), failed \(failed)."
    }
}

private struct PowerRenameView: View {
    @ObservedObject var viewModel: PowerRenameViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                TextField("Search", text: $viewModel.search)
                TextField("Replace with", text: $viewModel.replace)
            }
            Toggle("Use regular expression", isOn: $viewModel.useRegex)

            List(viewModel.items) { item in
                HStack {
                    Text(item.originalName).foregroundStyle(.secondary).lineLimit(1)
                    Image(systemName: "arrow.right").font(.caption).foregroundStyle(.secondary)
                    Text(item.newName).lineLimit(1)
                }
            }
            .frame(minHeight: 240)

            HStack {
                if let statusMessage = viewModel.statusMessage {
                    Text(statusMessage).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button("Rename \(viewModel.items.count) File(s)") { viewModel.applyRename() }
                    .disabled(viewModel.items.isEmpty || viewModel.search.isEmpty)
            }
        }
        .padding()
        .frame(minWidth: 480, minHeight: 340)
    }
}

final class PowerRenamePanelController: NSWindowController {
    private let viewModel = PowerRenameViewModel()

    convenience init() {
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 500, height: 380),
                             styleMask: [.titled, .closable, .resizable, .utilityWindow],
                             backing: .buffered,
                             defer: false)
        panel.title = "PowerRename"
        panel.level = .floating
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        self.init(window: panel)
        panel.contentView = NSHostingView(rootView: PowerRenameView(viewModel: viewModel))
    }

    func show(paths: [String]) {
        viewModel.load(paths: paths)
        NSApp.activate(ignoringOtherApps: true)
        window?.center()
        window?.makeKeyAndOrderFront(nil)
    }

    func closePanel() {
        window?.close()
    }
}
