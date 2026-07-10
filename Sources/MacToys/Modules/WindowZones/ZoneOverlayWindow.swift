import AppKit

/// A click-through, borderless full-screen overlay that draws the current
/// zone grid and highlights whichever zone the cursor is over. One instance
/// is shown per active drag, positioned over whichever screen the cursor is
/// currently on.
final class ZoneOverlayWindow: NSWindow {
    private let zoneView = ZoneOverlayView()

    init(screen: NSScreen) {
        super.init(contentRect: screen.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        isReleasedWhenClosed = false
        zoneView.frame = NSRect(origin: .zero, size: screen.frame.size)
        contentView = zoneView
    }

    /// `zones` and cursor location are in the window's own local coordinate
    /// space (already offset by the screen's origin).
    func update(zones: [CGRect], highlighted: Int?) {
        zoneView.zones = zones
        zoneView.highlighted = highlighted
        zoneView.needsDisplay = true
    }
}

private final class ZoneOverlayView: NSView {
    var zones: [CGRect] = []
    var highlighted: Int?

    override func draw(_ dirtyRect: NSRect) {
        NSColor.clear.setFill()
        dirtyRect.fill()

        for (index, zone) in zones.enumerated() {
            let path = NSBezierPath(roundedRect: zone.insetBy(dx: 4, dy: 4), xRadius: 14, yRadius: 14)
            if index == highlighted {
                NSColor.controlAccentColor.withAlphaComponent(0.55).setFill()
                path.fill()
                NSColor.controlAccentColor.setStroke()
                path.lineWidth = 3
            } else {
                NSColor.controlBackgroundColor.withAlphaComponent(0.30).setFill()
                path.fill()
                NSColor.white.withAlphaComponent(0.35).setStroke()
                path.lineWidth = 1.5
            }
            path.stroke()
        }
    }
}
