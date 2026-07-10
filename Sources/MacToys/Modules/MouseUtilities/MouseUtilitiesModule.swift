import SwiftUI

final class MouseUtilitiesModule: BaseModule {
    private let controller = FindMyMouseController()

    init() {
        super.init(id: "mouseUtilities", name: "Mouse Utilities",
                    summary: "Find My Mouse: tap Control twice quickly to highlight the cursor.",
                    iconSystemName: "cursorarrow.motionlines")
    }

    override func start() { controller.start() }
    override func stop() { controller.stop() }

    override func makeSettingsView() -> AnyView {
        AnyView(MouseUtilitiesSettingsView())
    }
}
