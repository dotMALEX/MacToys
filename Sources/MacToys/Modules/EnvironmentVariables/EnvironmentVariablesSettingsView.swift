import SwiftUI

struct EnvironmentVariablesSettingsView: View {
    @ObservedObject var module: EnvironmentVariablesModule
    @State private var newProfileName = ""

    var body: some View {
        Form {
            Section("Active profile") {
                Picker("Currently applied", selection: $module.activeProfileID) {
                    Text("None").tag(UUID?.none)
                    ForEach(module.profiles) { profile in
                        Text(profile.name).tag(profile.id as UUID?)
                    }
                }
                Text("New Terminal windows pick up the active profile's variables automatically. Windows already open need to be restarted.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Profiles") {
                if module.profiles.isEmpty {
                    Text("No profiles yet.").foregroundStyle(.secondary)
                }
                ForEach(module.profiles) { profile in
                    ProfileEditor(module: module, profileID: profile.id, name: profile.name)
                }

                HStack {
                    TextField("New profile name", text: $newProfileName)
                    Button("Add Profile") {
                        let trimmed = newProfileName.trimmingCharacters(in: .whitespaces)
                        guard !trimmed.isEmpty else { return }
                        module.addProfile(name: trimmed)
                        newProfileName = ""
                    }
                }
            }
        }
        .formStyle(.grouped)
    }
}

private struct ProfileEditor: View {
    @ObservedObject var module: EnvironmentVariablesModule
    let profileID: UUID
    let name: String

    private var variables: [EnvVariable] {
        module.profiles.first { $0.id == profileID }?.variables ?? []
    }

    var body: some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(variables) { variable in
                    HStack {
                        TextField("KEY", text: keyBinding(variable))
                            .frame(width: 160)
                            .font(.system(.body, design: .monospaced))
                        TextField("value", text: valueBinding(variable))
                        Button {
                            module.removeVariable(variable.id, fromProfile: profileID)
                        } label: {
                            Image(systemName: "minus.circle")
                        }
                        .buttonStyle(.borderless)
                    }
                }
                HStack {
                    Button("Add Variable") { module.addVariable(toProfile: profileID) }
                    Spacer()
                    Button("Delete Profile", role: .destructive) {
                        module.deleteProfile(id: profileID)
                    }
                }
            }
            .padding(.top, 4)
        } label: {
            Text(name)
        }
    }

    private func keyBinding(_ variable: EnvVariable) -> Binding<String> {
        Binding(get: { variable.key }, set: { module.updateVariable(variable.id, fromProfile: profileID, key: $0) })
    }

    private func valueBinding(_ variable: EnvVariable) -> Binding<String> {
        Binding(get: { variable.value }, set: { module.updateVariable(variable.id, fromProfile: profileID, value: $0) })
    }
}
