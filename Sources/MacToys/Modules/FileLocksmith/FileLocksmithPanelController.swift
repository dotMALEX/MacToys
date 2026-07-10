import AppKit
import SwiftUI

enum FileLocksmithStatus {
    case loading
    case results([LockingProcess])
    case noSelection
    case notAuthorized
    case error(String)
}

final class FileLocksmithViewModel: ObservableObject {
    @Published var path: String = ""
    @Published var status: FileLocksmithStatus = .noSelection

    func refresh(selectionResult: FinderSelectionResult) {
        switch selectionResult {
        case .path(let path):
            self.path = path
            checkLocks(path: path)
        case .noSelection:
            path = ""
            status = .noSelection
        case .notAuthorized:
            path = ""
            status = .notAuthorized
        case .otherError(let message):
            path = ""
            status = .error(message)
        }
    }

    func quit(_ process: LockingProcess) {
        if let app = NSRunningApplication(processIdentifier: process.pid) {
            app.terminate()
        } else {
            kill(process.pid, SIGTERM)
        }
        let path = path
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self, !path.isEmpty else { return }
            self.checkLocks(path: path)
        }
    }

    private func checkLocks(path: String) {
        status = .loading
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let results = LsofRunner.processesLocking(path: path)
            DispatchQueue.main.async {
                self?.status = .results(results)
            }
        }
    }
}

private struct FileLocksmithView: View {
    @ObservedObject var viewModel: FileLocksmithViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !viewModel.path.isEmpty {
                Text(viewModel.path)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .truncationMode(.middle)
            }

            switch viewModel.status {
            case .loading:
                ProgressView("Checking…")
                    .frame(maxWidth: .infinity, alignment: .center)

            case .results(let processes):
                if processes.isEmpty {
                    Text("No processes currently have this open.")
                        .foregroundStyle(.secondary)
                } else {
                    List(processes) { process in
                        HStack {
                            Text(process.name)
                            Text("(\(process.pid))").foregroundStyle(.secondary).font(.caption)
                            Spacer()
                            Button("Quit") { viewModel.quit(process) }
                        }
                    }
                }

            case .noSelection:
                Text("Nothing selected in Finder. Select a file or folder, then try again.")
                    .foregroundStyle(.secondary)

            case .notAuthorized:
                VStack(alignment: .leading, spacing: 8) {
                    Label("MacToys isn't authorized to control Finder", systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    Text("Check System Settings → Privacy & Security → Automation → MacToys, and make sure Finder is turned on.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Open Settings…") {
                        Permissions.openAutomationSettings()
                    }
                }

            case .error(let message):
                Label(message, systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
            }
        }
        .padding()
        .frame(minWidth: 380, minHeight: 280)
    }
}

final class FileLocksmithPanelController: NSWindowController {
    private let viewModel = FileLocksmithViewModel()

    convenience init() {
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 420, height: 320),
                             styleMask: [.titled, .closable, .resizable, .utilityWindow],
                             backing: .buffered,
                             defer: false)
        panel.title = "File Locksmith"
        panel.level = .floating
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        self.init(window: panel)
        panel.contentView = NSHostingView(rootView: FileLocksmithView(viewModel: viewModel))
    }

    func show(selectionResult: FinderSelectionResult) {
        viewModel.refresh(selectionResult: selectionResult)
        NSApp.activate(ignoringOtherApps: true)
        window?.center()
        window?.makeKeyAndOrderFront(nil)
    }

    func closePanel() {
        window?.close()
    }
}
