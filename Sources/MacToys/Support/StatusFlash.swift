import AppKit

/// A brief text-only HUD near a screen point — simple confirm/error feedback
/// for hotkey-triggered actions that don't warrant their own panel.
enum StatusFlash {
    static func show(text: String, near point: CGPoint, color: NSColor = .labelColor, duration: TimeInterval = 1.6) {
        let font = NSFont.systemFont(ofSize: 13, weight: .medium)
        let textSize = (text as NSString).size(withAttributes: [.font: font])
        let padding: CGFloat = 14
        let size = CGSize(width: textSize.width + padding * 2 + 18, height: textSize.height + padding)
        let origin = CGPoint(x: point.x + 16, y: point.y - size.height - 16)

        let window = NSWindow(contentRect: CGRect(origin: origin, size: size), styleMask: [.borderless], backing: .buffered, defer: false)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.ignoresMouseEvents = true
        window.level = .statusBar
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.isReleasedWhenClosed = false

        let view = FlashView(frame: NSRect(origin: .zero, size: size))
        view.text = text
        view.dotColor = color
        window.contentView = view

        window.orderFrontRegardless()
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            window.orderOut(nil)
        }
    }
}

private final class FlashView: NSView {
    var text: String = ""
    var dotColor: NSColor = .labelColor

    override func draw(_ dirtyRect: NSRect) {
        NSBezierPath(roundedRect: bounds, xRadius: 10, yRadius: 10).addClip()
        NSColor.windowBackgroundColor.withAlphaComponent(0.97).setFill()
        bounds.fill()

        let dotRect = NSRect(x: 12, y: bounds.midY - 4, width: 8, height: 8)
        dotColor.setFill()
        NSBezierPath(ovalIn: dotRect).fill()

        let attrs: [NSAttributedString.Key: Any] = [
            .foregroundColor: NSColor.labelColor,
            .font: NSFont.systemFont(ofSize: 13, weight: .medium),
        ]
        (text as NSString).draw(at: NSPoint(x: 28, y: bounds.midY - 8), withAttributes: attrs)
    }
}
