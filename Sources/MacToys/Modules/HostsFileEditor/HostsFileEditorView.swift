import SwiftUI

struct HostsFileEditorView: View {
    @ObservedObject var module: HostsFileModule

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Editing /etc/hosts").font(.headline)
                Spacer()
                if let statusMessage = module.statusMessage {
                    Text(statusMessage).font(.caption).foregroundStyle(.secondary)
                }
                Button("Reload") { module.reload() }
                Button(module.isSaving ? "Saving…" : "Save") { module.save() }
                    .disabled(!module.isDirty || module.isSaving)
            }

            List {
                ForEach(module.lines) { line in
                    HostsLineRow(module: module, line: line)
                }
            }
            .frame(minHeight: 300)

            HStack {
                Button("Add Entry") { module.addEntry() }
                Spacer()
                Text("Saving asks for your admin password — macOS's standard elevation prompt.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .frame(minWidth: 520, minHeight: 420)
    }
}

private struct HostsLineRow: View {
    @ObservedObject var module: HostsFileModule
    let line: HostsLine

    var body: some View {
        switch line.kind {
        case .entry(let ip, let hostname, let comment, let enabled):
            HStack {
                Toggle("", isOn: Binding(
                    get: { enabled },
                    set: { module.updateEntry(line.id, enabled: $0) }
                ))
                .labelsHidden()

                TextField("IP", text: Binding(
                    get: { ip },
                    set: { module.updateEntry(line.id, ip: $0) }
                ))
                .frame(width: 130)
                .font(.system(.body, design: .monospaced))

                TextField("hostname", text: Binding(
                    get: { hostname },
                    set: { module.updateEntry(line.id, hostname: $0) }
                ))
                .font(.system(.body, design: .monospaced))

                TextField("comment", text: Binding(
                    get: { comment },
                    set: { module.updateEntry(line.id, comment: $0) }
                ))
                .foregroundStyle(.secondary)

                Button {
                    module.removeEntry(line.id)
                } label: {
                    Image(systemName: "minus.circle")
                }
                .buttonStyle(.borderless)
            }
            .opacity(enabled ? 1.0 : 0.5)

        case .other:
            Text(line.raw.isEmpty ? " " : line.raw)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
        }
    }
}
