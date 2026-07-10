import SwiftUI

struct ModuleDetailView: View {
    @ObservedObject var state: ModuleState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: state.descriptor.iconSystemName)
                        .font(.system(size: 32))
                        .frame(width: 40)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(state.descriptor.name).font(.title2).bold()
                        Text(state.descriptor.summary).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if state.descriptor.isImplemented {
                        Toggle("Enabled", isOn: Binding(
                            get: { state.enabled },
                            set: { state.setEnabled($0) }
                        ))
                        .toggleStyle(.switch)
                    }
                }
                Divider()
                if let module = state.descriptor.module {
                    module.makeSettingsView()
                } else {
                    ComingSoonView(name: state.descriptor.name)
                }
                Spacer(minLength: 0)
            }
            .padding(24)
        }
    }
}
