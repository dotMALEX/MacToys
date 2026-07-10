import AppKit

/// One entry in the Command Palette list — an app to launch, or a built-in
/// MacToys action. `action` runs after the palette hides itself.
struct PaletteCommand: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String?
    let icon: NSImage?
    let action: () -> Void
}
