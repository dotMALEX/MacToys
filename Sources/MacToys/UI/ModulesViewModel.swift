import Foundation
import Combine

/// Observable wrapper around one ModuleDescriptor so SwiftUI can react to
/// its enabled state without the underlying module itself needing to be
/// observable.
final class ModuleState: ObservableObject, Identifiable {
    let descriptor: ModuleDescriptor
    @Published var enabled: Bool

    var id: String { descriptor.id }

    init(descriptor: ModuleDescriptor) {
        self.descriptor = descriptor
        self.enabled = descriptor.module?.isEnabled ?? false
    }

    func setEnabled(_ value: Bool) {
        enabled = value
        descriptor.module?.isEnabled = value
    }
}

final class ModulesViewModel: ObservableObject {
    let moduleStates: [ModuleState]
    let categories: [String]

    init(modules: [ModuleDescriptor]) {
        moduleStates = modules.map(ModuleState.init)
        let present = Set(modules.map(\.category))
        categories = ModuleCatalog.categoryOrder.filter { present.contains($0) }
    }

    func states(in category: String) -> [ModuleState] {
        moduleStates.filter { $0.descriptor.category == category }
    }

    func state(for id: String) -> ModuleState? {
        moduleStates.first { $0.id == id }
    }
}
