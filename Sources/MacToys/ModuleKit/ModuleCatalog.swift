import Foundation

/// Static display info for one entry in the sidebar. `module` is non-nil only
/// for utilities that are actually implemented; everything else renders as
/// a disabled "Coming soon" row so the full PowerToys-equivalent surface is
/// visible from day one.
struct ModuleDescriptor: Identifiable {
    let id: String
    let name: String
    let category: String
    let summary: String
    let iconSystemName: String
    let module: MacToysModule?

    var isImplemented: Bool { module != nil }
}

enum ModuleCatalog {
    static let categoryOrder = ["Window Management", "Input & Trackpad", "Utilities", "System", "Productivity"]

    static func all(
        touchpadHaptics: MacToysModule, windowZones: MacToysModule, advancedPaste: MacToysModule, awake: MacToysModule,
        commandPalette: MacToysModule, cropAndLock: MacToysModule, colorPicker: MacToysModule, commandNotFound: MacToysModule,
        environmentVariables: MacToysModule, fileLocksmith: MacToysModule, grabAndMove: MacToysModule, hostsEditor: MacToysModule,
        imageResizer: MacToysModule, powerRename: MacToysModule, peek: MacToysModule, newPlus: MacToysModule,
        textExtractor: MacToysModule, shortcutGuide: MacToysModule, lightSwitch: MacToysModule, mouseUtilities: MacToysModule,
        keyboardManager: MacToysModule, workspaces: MacToysModule, zoomIt: MacToysModule
    ) -> [ModuleDescriptor] {
        [
            // Window Management
            ModuleDescriptor(id: "windowZones", name: "Window Zones", category: "Window Management",
                              summary: "FancyZones-style layouts: hold Option and drag a window to snap it into a zone, or use keyboard shortcuts.",
                              iconSystemName: "rectangle.split.2x2", module: windowZones),
            ModuleDescriptor(id: "cropAndLock", name: "Crop And Lock", category: "Window Management",
                              summary: "Create a live thumbnail preview of the focused window. Not interactive: macOS has no reparenting API like PowerToys uses on Windows.",
                              iconSystemName: "crop", module: cropAndLock),
            ModuleDescriptor(id: "grabAndMove", name: "Grab And Move", category: "Window Management",
                              summary: "Move and resize windows by holding a modifier and dragging anywhere inside them.",
                              iconSystemName: "hand.draw", module: grabAndMove),

            // Input & Trackpad
            ModuleDescriptor(id: "touchpadHaptics", name: "Touchpad Haptics", category: "Input & Trackpad",
                              summary: "Taptic Engine clicks for trackpad scroll and pinch-zoom gestures, like a physical scroll wheel.",
                              iconSystemName: "hand.tap", module: touchpadHaptics),
            ModuleDescriptor(id: "keyboardManager", name: "Keyboard Manager", category: "Input & Trackpad",
                              summary: "Remap keys system-wide (simple 1:1 key remaps, e.g. Caps Lock \u{2192} Escape — not full shortcut-to-shortcut remapping).",
                              iconSystemName: "keyboard", module: keyboardManager),
            ModuleDescriptor(id: "mouseUtilities", name: "Mouse Utilities", category: "Input & Trackpad",
                              summary: "Find My Mouse: tap Control twice to highlight the cursor. (Highlighter/jump-to-click/crosshairs scoped out for now.)",
                              iconSystemName: "cursorarrow.motionlines", module: mouseUtilities),
            ModuleDescriptor(id: "advancedPaste", name: "Advanced Paste", category: "Input & Trackpad",
                              summary: "Paste clipboard text reformatted into plain text, case conversions, JSON, lists, or an AI-transformed variant.",
                              iconSystemName: "doc.on.clipboard", module: advancedPaste),

            // Utilities
            ModuleDescriptor(id: "colorPicker", name: "Color Picker", category: "Utilities",
                              summary: "A system-wide eyedropper to sample colors from anywhere on screen.",
                              iconSystemName: "eyedropper", module: colorPicker),
            ModuleDescriptor(id: "textExtractor", name: "Text Extractor", category: "Utilities",
                              summary: "OCR any region of the screen straight to the clipboard.",
                              iconSystemName: "text.viewfinder", module: textExtractor),
            ModuleDescriptor(id: "imageResizer", name: "Image Resizer", category: "Utilities",
                              summary: "Batch-resize images selected in Finder (no right-click Quick Action; same reason as Finder Add-ons — see below).",
                              iconSystemName: "photo", module: imageResizer),
            ModuleDescriptor(id: "powerRename", name: "PowerRename", category: "Utilities",
                              summary: "Bulk rename files with search/replace, regex, and a live preview.",
                              iconSystemName: "textformat.abc", module: powerRename),
            ModuleDescriptor(id: "peek", name: "Peek", category: "Utilities",
                              summary: "Preview file contents without opening an app or losing focus. Wraps macOS's built-in Quick Look (Space already does this in Finder).",
                              iconSystemName: "eye", module: peek),
            ModuleDescriptor(id: "newPlus", name: "New+", category: "Utilities",
                              summary: "Create files and folders in Finder from your own template set.",
                              iconSystemName: "doc.badge.plus", module: newPlus),
            ModuleDescriptor(id: "finderAddOns", name: "Finder Add-ons", category: "Utilities",
                              summary: "Preview pane and thumbnail rendering for more file types in Finder. Not currently implementable: Quick Look/Finder Sync extensions are separate .appex bundles built via Xcode project targets, which Swift Package Manager doesn't support.",
                              iconSystemName: "doc.text.magnifyingglass", module: nil),
            ModuleDescriptor(id: "fileLocksmith", name: "File Locksmith", category: "Utilities",
                              summary: "See which processes have a given file open — select it in Finder, then use the shortcut (no right-click integration; same reason as Finder Add-ons).",
                              iconSystemName: "lock.doc", module: fileLocksmith),

            // System
            ModuleDescriptor(id: "awake", name: "Awake", category: "System",
                              summary: "Keep the Mac awake without touching Energy Saver settings.",
                              iconSystemName: "cup.and.saucer", module: awake),
            ModuleDescriptor(id: "commandNotFound", name: "Command Not Found", category: "System",
                              summary: "Suggests a Homebrew package to install when a shell command isn't found.",
                              iconSystemName: "terminal", module: commandNotFound),
            ModuleDescriptor(id: "environmentVariables", name: "Environment Variables", category: "System",
                              summary: "Manage shell environment variables in named, swappable profiles.",
                              iconSystemName: "list.bullet.rectangle", module: environmentVariables),
            ModuleDescriptor(id: "hostsEditor", name: "Hosts File Editor", category: "System",
                              summary: "Edit /etc/hosts with validation, comments, and one-click enable/disable.",
                              iconSystemName: "network", module: hostsEditor),
            ModuleDescriptor(id: "lightSwitch", name: "Light Switch", category: "System",
                              summary: "Switch between light and dark appearance on a schedule.",
                              iconSystemName: "circle.lefthalf.filled", module: lightSwitch),
            // Productivity
            ModuleDescriptor(id: "commandPalette", name: "Command Palette", category: "Productivity",
                              summary: "A fast, customizable launcher for commands, apps, and tools.",
                              iconSystemName: "command", module: commandPalette),
            ModuleDescriptor(id: "shortcutGuide", name: "Shortcut Guide", category: "Productivity",
                              summary: "Look up keyboard shortcuts for the frontmost app, read live from its own menu bar.",
                              iconSystemName: "questionmark.square", module: shortcutGuide),
            ModuleDescriptor(id: "workspaces", name: "Workspaces", category: "Productivity",
                              summary: "Launch a set of apps into saved window positions with one click.",
                              iconSystemName: "square.grid.3x3", module: workspaces),
            ModuleDescriptor(id: "zoomIt", name: "ZoomIt", category: "Productivity",
                              summary: "Freeze-frame screen zoom with click-to-pan and simple red-ink annotation, for walking through something on a call or in a demo.",
                              iconSystemName: "plus.magnifyingglass", module: zoomIt),
        ]
    }
}
