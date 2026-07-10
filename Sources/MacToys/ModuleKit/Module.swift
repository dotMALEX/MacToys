import SwiftUI

/// A single MacToys utility. Implemented modules provide real start/stop
/// behavior and a settings view; unimplemented ones are represented only by
/// a `ModuleDescriptor` with `module == nil` and show as "Coming soon".
protocol MacToysModule: AnyObject {
    var id: String { get }
    var name: String { get }
    var summary: String { get }
    var iconSystemName: String { get }
    var isEnabled: Bool { get set }

    func start()
    func stop()
    func makeSettingsView() -> AnyView
}

/// Base class handling persisted enabled/disabled state via UserDefaults and
/// dispatching to start()/stop() on change. Subclasses override start/stop
/// and makeSettingsView.
class BaseModule: MacToysModule {
    let id: String
    let name: String
    let summary: String
    let iconSystemName: String

    private var enabledDefaultsKey: String { "module.\(id).enabled" }

    var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: enabledDefaultsKey) }
        set {
            guard newValue != isEnabled else { return }
            UserDefaults.standard.set(newValue, forKey: enabledDefaultsKey)
            if newValue { start() } else { stop() }
        }
    }

    init(id: String, name: String, summary: String, iconSystemName: String) {
        self.id = id
        self.name = name
        self.summary = summary
        self.iconSystemName = iconSystemName
    }

    func start() {}
    func stop() {}
    func makeSettingsView() -> AnyView { AnyView(EmptyView()) }

    /// Call once at app launch so a module that was left enabled last run
    /// resumes automatically.
    func restoreStateIfEnabled() {
        if isEnabled { start() }
    }
}
