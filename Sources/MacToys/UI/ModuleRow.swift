import SwiftUI

struct ModuleRow: View {
    @ObservedObject var state: ModuleState

    var body: some View {
        HStack {
            Image(systemName: state.descriptor.iconSystemName)
                .frame(width: 20)
                .foregroundStyle(state.descriptor.isImplemented ? .primary : .secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(state.descriptor.name)
                if !state.descriptor.isImplemented {
                    Text("Coming soon")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { state.enabled },
                set: { state.setEnabled($0) }
            ))
            .labelsHidden()
            .toggleStyle(.switch)
            .disabled(!state.descriptor.isImplemented)
        }
        .padding(.vertical, 2)
        .opacity(state.descriptor.isImplemented ? 1.0 : 0.6)
    }
}
