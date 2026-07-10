import SwiftUI

final class CommandNotFoundModule: BaseModule {
    init() {
        super.init(id: "commandNotFound", name: "Command Not Found",
                    summary: "Suggests a Homebrew package to install when a shell command isn't found.",
                    iconSystemName: "terminal")
    }

    override func start() {
        ZshHookInstaller.install()
    }

    override func stop() {
        ZshHookInstaller.uninstall()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(CommandNotFoundSettingsView())
    }
}
