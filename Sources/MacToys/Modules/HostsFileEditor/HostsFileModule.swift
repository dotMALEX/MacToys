import SwiftUI

final class HostsFileModule: BaseModule, ObservableObject {
    @Published var lines: [HostsLine] = []
    @Published var isDirty = false
    @Published var statusMessage: String?
    @Published var isSaving = false

    init() {
        super.init(id: "hostsEditor", name: "Hosts File Editor",
                    summary: "Edit /etc/hosts with validation, comments, and one-click enable/disable.",
                    iconSystemName: "network")
        reload()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(HostsFileEditorView(module: self))
    }

    func reload() {
        lines = HostsLineParser.parse(HostsFileWriter.read())
        isDirty = false
        statusMessage = nil
    }

    func addEntry() {
        lines.append(HostsLine(raw: "", kind: .entry(ip: "127.0.0.1", hostname: "example.local", comment: "", enabled: true)))
        isDirty = true
    }

    func removeEntry(_ id: UUID) {
        lines.removeAll { $0.id == id }
        isDirty = true
    }

    func updateEntry(_ id: UUID, ip: String? = nil, hostname: String? = nil, comment: String? = nil, enabled: Bool? = nil) {
        guard let index = lines.firstIndex(where: { $0.id == id }),
              case .entry(var currentIP, var currentHostname, var currentComment, var currentEnabled) = lines[index].kind else {
            return
        }
        if let ip { currentIP = ip }
        if let hostname { currentHostname = hostname }
        if let comment { currentComment = comment }
        if let enabled { currentEnabled = enabled }
        lines[index].kind = .entry(ip: currentIP, hostname: currentHostname, comment: currentComment, enabled: currentEnabled)
        isDirty = true
    }

    func save() {
        let content = HostsLineParser.serialize(lines)
        isSaving = true
        statusMessage = nil
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            do {
                try HostsFileWriter.write(content)
                DispatchQueue.main.async {
                    self?.isSaving = false
                    self?.statusMessage = "Saved."
                    self?.reload()
                }
            } catch {
                DispatchQueue.main.async {
                    self?.isSaving = false
                    self?.statusMessage = "Save failed: \(error.localizedDescription)"
                }
            }
        }
    }
}
