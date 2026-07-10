import SwiftUI

struct CommandNotFoundSettingsView: View {
    @State private var installed = ZshHookInstaller.isInstalled

    private var hasHomebrew: Bool {
        FileManager.default.fileExists(atPath: "/opt/homebrew/bin/brew")
            || FileManager.default.fileExists(atPath: "/usr/local/bin/brew")
    }

    var body: some View {
        Form {
            Section("How it works") {
                Text("Adds a command_not_found_handler function to ~/.zshrc. When zsh can't find a command you typed, it searches Homebrew and suggests \"brew install <package>\" if a match exists.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("Open a new terminal tab or window after enabling — shells already running won't pick up the change.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Status") {
                HStack {
                    Image(systemName: installed ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(installed ? .green : .secondary)
                    Text(installed ? "Installed in ~/.zshrc" : "Not installed")
                }
            }

            if !hasHomebrew {
                Section("Homebrew") {
                    Text("Homebrew doesn't appear to be installed — this feature needs it to suggest packages.")
                        .foregroundStyle(.orange)
                }
            }
        }
        .formStyle(.grouped)
        .onAppear { installed = ZshHookInstaller.isInstalled }
    }
}
