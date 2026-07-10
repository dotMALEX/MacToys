import SwiftUI

struct WorkspacesSettingsView: View {
    @ObservedObject var module: WorkspacesModule
    @State private var newName = ""

    var body: some View {
        Form {
            Section("Shortcut") {
                HStack {
                    Text("Show workspace launcher menu")
                    Spacer()
                    Text("⌃⌥W").font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                }
            }

            Section("Save current layout") {
                HStack {
                    TextField("Workspace name", text: $newName)
                    Button("Save") {
                        let trimmed = newName.trimmingCharacters(in: .whitespaces)
                        guard !trimmed.isEmpty else { return }
                        module.saveCurrentLayout(name: trimmed)
                        newName = ""
                    }
                }
                Text("Captures every regular app currently running and its main window's position and size.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Saved workspaces") {
                if module.workspaces.isEmpty {
                    Text("No workspaces yet.").foregroundStyle(.secondary)
                } else {
                    ForEach(module.workspaces) { workspace in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(workspace.name)
                                Text("\(workspace.apps.count) app(s)").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Launch") { module.launch(workspace) }
                            Button {
                                module.deleteWorkspace(id: workspace.id)
                            } label: {
                                Image(systemName: "trash")
                            }
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}
