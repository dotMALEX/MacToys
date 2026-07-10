import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel: ModulesViewModel
    @State private var selection: String?

    init(modules: [ModuleDescriptor]) {
        _viewModel = StateObject(wrappedValue: ModulesViewModel(modules: modules))
    }

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                ForEach(viewModel.categories, id: \.self) { category in
                    Section(category) {
                        ForEach(viewModel.states(in: category)) { state in
                            ModuleRow(state: state)
                                .tag(state.id)
                        }
                    }
                }
            }
            .listStyle(.sidebar)
            .navigationSplitViewColumnWidth(min: 240, ideal: 260)
        } detail: {
            if let selection, let state = viewModel.state(for: selection) {
                ModuleDetailView(state: state)
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "square.grid.2x2").font(.system(size: 40)).foregroundStyle(.secondary)
                    Text("Select a module").foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(minWidth: 760, minHeight: 480)
        .onAppear {
            if selection == nil {
                selection = viewModel.categories.first.flatMap { viewModel.states(in: $0).first?.id }
            }
        }
    }
}
