import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var settingsWindowController: SettingsWindowController?

    private let touchpadHaptics = TouchpadHapticsModule()
    private let windowZones = WindowZonesModule()
    private let advancedPaste = AdvancedPasteModule()
    private let awake = AwakeModule()
    private let commandPalette = CommandPaletteModule()
    private let cropAndLock = CropAndLockModule()
    private let colorPicker = ColorPickerModule()
    private let commandNotFound = CommandNotFoundModule()
    private let environmentVariables = EnvironmentVariablesModule()
    private let fileLocksmith = FileLocksmithModule()
    private let grabAndMove = GrabAndMoveModule()
    private let hostsEditor = HostsFileModule()
    private let imageResizer = ImageResizerModule()
    private let powerRename = PowerRenameModule()
    private let peek = PeekModule()
    private let newPlus = NewPlusModule()
    private let textExtractor = TextExtractorModule()
    private let shortcutGuide = ShortcutGuideModule()
    private let lightSwitch = LightSwitchModule()
    private let mouseUtilities = MouseUtilitiesModule()
    private let keyboardManager = KeyboardManagerModule()
    private let workspaces = WorkspacesModule()
    private let zoomIt = ZoomItModule()

    private lazy var modules: [ModuleDescriptor] = ModuleCatalog.all(
        touchpadHaptics: touchpadHaptics,
        windowZones: windowZones,
        advancedPaste: advancedPaste,
        awake: awake,
        commandPalette: commandPalette,
        cropAndLock: cropAndLock,
        colorPicker: colorPicker,
        commandNotFound: commandNotFound,
        environmentVariables: environmentVariables,
        fileLocksmith: fileLocksmith,
        grabAndMove: grabAndMove,
        hostsEditor: hostsEditor,
        imageResizer: imageResizer,
        powerRename: powerRename,
        peek: peek,
        newPlus: newPlus,
        textExtractor: textExtractor,
        shortcutGuide: shortcutGuide,
        lightSwitch: lightSwitch,
        mouseUtilities: mouseUtilities,
        keyboardManager: keyboardManager,
        workspaces: workspaces,
        zoomIt: zoomIt
    )

    func applicationDidFinishLaunching(_ notification: Notification) {
        Permissions.requestAccessibilityIfNeeded()
        Permissions.requestInputMonitoringIfNeeded()

        commandPalette.openSettingsHandler = { [weak self] in self?.openSettings() }
        commandPalette.quitHandler = { [weak self] in self?.quit() }

        touchpadHaptics.restoreStateIfEnabled()
        windowZones.restoreStateIfEnabled()
        advancedPaste.restoreStateIfEnabled()
        awake.restoreStateIfEnabled()
        commandPalette.restoreStateIfEnabled()
        cropAndLock.restoreStateIfEnabled()
        colorPicker.restoreStateIfEnabled()
        commandNotFound.restoreStateIfEnabled()
        environmentVariables.restoreStateIfEnabled()
        fileLocksmith.restoreStateIfEnabled()
        grabAndMove.restoreStateIfEnabled()
        hostsEditor.restoreStateIfEnabled()
        imageResizer.restoreStateIfEnabled()
        powerRename.restoreStateIfEnabled()
        peek.restoreStateIfEnabled()
        newPlus.restoreStateIfEnabled()
        textExtractor.restoreStateIfEnabled()
        shortcutGuide.restoreStateIfEnabled()
        lightSwitch.restoreStateIfEnabled()
        mouseUtilities.restoreStateIfEnabled()
        keyboardManager.restoreStateIfEnabled()
        workspaces.restoreStateIfEnabled()
        zoomIt.restoreStateIfEnabled()

        buildStatusItem()
    }

    private func buildStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "square.grid.2x2", accessibilityDescription: "MacToys")

        let menu = NSMenu()

        let openItem = NSMenuItem(title: "Open MacToys…", action: #selector(openSettings), keyEquivalent: ",")
        openItem.target = self
        menu.addItem(openItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quit MacToys", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc private func openSettings() {
        if settingsWindowController == nil {
            settingsWindowController = SettingsWindowController(modules: modules)
        }
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        settingsWindowController?.showWindow(nil)
        settingsWindowController?.window?.makeKeyAndOrderFront(nil)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
