import AppKit

/// A brief HUD near the cursor confirming which color was just copied.
enum ColorSwatchOverlay {
    static func flash(color: NSColor, hex: String, near point: CGPoint) {
        let size = CGSize(width: 160, height: 44)
        let origin = CGPoint(x: point.x + 16, y: point.y - size.height - 16)
        let window = NSWindow(contentRect: CGRect(origin: origin, size: size), styleMask: [.borderless], backing: .buffered, defer: false)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.ignoresMouseEvents = true
        window.level = .statusBar
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.isReleasedWhenClosed = false

        let view = SwatchView(frame: NSRect(origin: .zero, size: size))
        view.color = color
        view.hexText = hex
        window.contentView = view

        window.orderFrontRegardless()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            window.orderOut(nil)
        }
    }
}

private final class SwatchView: NSView {
    var color: NSColor = .white
    var hexText: String = ""

    override func draw(_ dirtyRect: NSRect) {
        NSBezierPath(roundedRect: bounds, xRadius: 10, yRadius: 10).addClip()
        NSColor.windowBackgroundColor.withAlphaComponent(0.97).setFill()
        bounds.fill()

        let swatchRect = NSRect(x: 10, y: 10, width: 24, height: 24)
        let swatchPath = NSBezierPath(roundedRect: swatchRect, xRadius: 5, yRadius: 5)
        color.setFill()
        swatchPath.fill()
        NSColor.separatorColor.setStroke()
        swatchPath.stroke()

        let text = "Copied \(hexText)" as NSString
        let attrs: [NSAttributedString.Key: Any] = [
            .foregroundColor: NSColor.labelColor,
            .font: NSFont.systemFont(ofSize: 13, weight: .medium),
        ]
        text.draw(at: NSPoint(x: 44, y: 15), withAttributes: attrs)
    }
}
