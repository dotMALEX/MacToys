import SwiftUI

final class GrabAndMoveModule: BaseModule {
    private let controller = GrabAndMoveController()

    init() {
        super.init(id: "grabAndMove", name: "Grab And Move",
                    summary: "Move and resize windows by holding a modifier and dragging anywhere inside them.",
                    iconSystemName: "hand.draw")
    }

    override func start() { controller.start() }
    override func stop() { controller.stop() }

    override func makeSettingsView() -> AnyView {
        AnyView(GrabAndMoveSettingsView())
    }
}
