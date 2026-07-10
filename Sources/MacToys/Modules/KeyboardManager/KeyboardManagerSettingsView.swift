import SwiftUI

struct KeyboardManagerSettingsView: View {
    @ObservedObject var module: KeyboardManagerModule
    @State private var fromKey: CGKeyCode = RemappableKeys.all[0].id
    @State private var toKey: CGKeyCode = RemappableKeys.all[1].id

    var body: some View {
        Form {
            Section("Remaps") {
                if module.remaps.isEmpty {
                    Text("No remaps yet.").foregroundStyle(.secondary)
                }
                ForEach(module.remaps) { remap in
                    HStack {
                        Text(RemappableKeys.name(for: remap.from))
                        Image(systemName: "arrow.right").foregroundStyle(.secondary)
                        Text(RemappableKeys.name(for: remap.to))
                        Spacer()
                        Button {
                            module.removeRemap(id: remap.id)
                        } label: {
                            Image(systemName: "minus.circle")
                        }
                        .buttonStyle(.borderless)
                    }
                }

                HStack {
                    Picker("From", selection: $fromKey) {
                        ForEach(RemappableKeys.all) { key in
                            Text(key.name).tag(key.id)
                        }
                    }
                    Picker("To", selection: $toKey) {
                        ForEach(RemappableKeys.all) { key in
                            Text(key.name).tag(key.id)
                        }
                    }
                    Button("Add") {
                        module.addRemap(from: fromKey, to: toKey)
                    }
                }
            }

            Section {
                Text("A common use: remap Caps Lock to Escape. Takes effect immediately while this module is enabled.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
