import SwiftUI

struct ComingSoonView: View {
    let name: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Not built yet", systemImage: "hammer")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("\(name) is on the roadmap but doesn't have an implementation in MacToys yet.")
                .foregroundStyle(.secondary)
        }
    }
}
