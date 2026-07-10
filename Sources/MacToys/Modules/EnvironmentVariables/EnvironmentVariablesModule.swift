import Foundation
import SwiftUI

final class EnvironmentVariablesModule: BaseModule, ObservableObject {
    private static let profilesDefaultsKey = "environmentVariables.profiles"
    private static let activeProfileDefaultsKey = "environmentVariables.activeProfileID"

    @Published var profiles: [EnvProfile] {
        didSet { persistProfiles() }
    }
    @Published var activeProfileID: UUID? {
        didSet {
            UserDefaults.standard.set(activeProfileID?.uuidString, forKey: Self.activeProfileDefaultsKey)
            applyActiveProfileIfEnabled()
        }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.profilesDefaultsKey),
           let decoded = try? JSONDecoder().decode([EnvProfile].self, from: data) {
            profiles = decoded
        } else {
            profiles = []
        }
        activeProfileID = UserDefaults.standard.string(forKey: Self.activeProfileDefaultsKey).flatMap(UUID.init(uuidString:))

        super.init(id: "environmentVariables", name: "Environment Variables",
                    summary: "Manage shell environment variables in named, swappable profiles.",
                    iconSystemName: "list.bullet.rectangle")
    }

    override func start() {
        EnvFileWriter.install()
        applyActiveProfileIfEnabled()
    }

    override func stop() {
        EnvFileWriter.uninstall()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(EnvironmentVariablesSettingsView(module: self))
    }

    // MARK: - Profile management

    func addProfile(name: String) {
        profiles.append(EnvProfile(name: name))
    }

    func deleteProfile(id: UUID) {
        profiles.removeAll { $0.id == id }
        if activeProfileID == id {
            activeProfileID = nil
        }
    }

    func addVariable(toProfile profileID: UUID) {
        guard let index = profiles.firstIndex(where: { $0.id == profileID }) else { return }
        profiles[index].variables.append(EnvVariable())
        if profileID == activeProfileID { applyActiveProfileIfEnabled() }
    }

    func removeVariable(_ variableID: UUID, fromProfile profileID: UUID) {
        guard let index = profiles.firstIndex(where: { $0.id == profileID }) else { return }
        profiles[index].variables.removeAll { $0.id == variableID }
        if profileID == activeProfileID { applyActiveProfileIfEnabled() }
    }

    func updateVariable(_ variableID: UUID, fromProfile profileID: UUID, key: String? = nil, value: String? = nil) {
        guard let profileIndex = profiles.firstIndex(where: { $0.id == profileID }),
              let varIndex = profiles[profileIndex].variables.firstIndex(where: { $0.id == variableID }) else {
            return
        }
        if let key { profiles[profileIndex].variables[varIndex].key = key }
        if let value { profiles[profileIndex].variables[varIndex].value = value }
        if profileID == activeProfileID { applyActiveProfileIfEnabled() }
    }

    // MARK: - Persistence / apply

    private func persistProfiles() {
        guard let data = try? JSONEncoder().encode(profiles) else { return }
        UserDefaults.standard.set(data, forKey: Self.profilesDefaultsKey)
    }

    private func applyActiveProfileIfEnabled() {
        guard isEnabled else { return }
        let variables = profiles.first { $0.id == activeProfileID }?.variables ?? []
        EnvFileWriter.writeActiveVariables(variables)
    }
}
