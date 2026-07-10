import AppKit

/// A converging ring animation around the cursor — one borderless overlay
/// per screen, self-dismissing once the animation completes.
enum FindMyMouseOverlay {
    static func flash() {
        let cursorLocation = NSEvent.mouseLocation
        for screen in NSScreen.screens where screen.frame.contains(cursorLocation) {
            let window = NSWindow(contentRect: screen.frame, styleMask: [.borderless], backing: .buffered, defer: false)
            window.isOpaque = false
            window.backgroundColor = .clear
            window.hasShadow = false
            window.ignoresMouseEvents = true
            window.level = .screenSaver
            window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
            window.isReleasedWhenClosed = false

            let localPoint = CGPoint(x: cursorLocation.x - screen.frame.minX, y: cursorLocation.y - screen.frame.minY)
            let view = SpotlightView(frame: NSRect(origin: .zero, size: screen.frame.size))
            view.targetPoint = localPoint
            window.contentView = view
            window.orderFrontRegardless()

            view.animateIn {
                window.orderOut(nil)
            }
        }
    }
}

private final class SpotlightView: NSView {
    var targetPoint: CGPoint = .zero
    private var progress: CGFloat = 0
    private var animationTimer: Timer?

    func animateIn(completion: @escaping () -> Void) {
        progress = 0
        let startTime = Date()
        let duration: TimeInterval = 0.7
        let timer = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] timer in
            guard let self else { timer.invalidate(); return }
            let elapsed = Date().timeIntervalSince(startTime)
            self.progress = min(CGFloat(elapsed / duration), 1)
            self.needsDisplay = true
            if elapsed >= duration {
                timer.invalidate()
                completion()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        animationTimer = timer
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.clear.setFill()
        dirtyRect.fill()

        let maxRadius = max(bounds.width, bounds.height)
        let radius = maxRadius * (1 - progress) * 0.5 + 20
        let alpha = 1 - progress

        let ringRect = NSRect(x: targetPoint.x - radius, y: targetPoint.y - radius, width: radius * 2, height: radius * 2)
        let path = NSBezierPath(ovalIn: ringRect)
        NSColor.systemYellow.withAlphaComponent(alpha).setStroke()
        path.lineWidth = 4
        path.stroke()
    }
}
