import AppKit

/// A full-screen freeze-frame magnifier: captures one still image, then lets
/// the user click to re-center the zoomed view and drag to draw red-ink
/// annotations over it — matching how the real (Windows) ZoomIt behaves,
/// which is also a freeze-frame tool rather than a live-following one.
final class ZoomOverlayWindow: NSWindow {
    private var hostedView: ZoomOverlayView!

    static func present(image: CGImage, screen: NSScreen, cursorLocation: NSPoint, onClose: @escaping () -> Void) -> ZoomOverlayWindow {
        let window = ZoomOverlayWindow(contentRect: screen.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.level = .screenSaver
        window.isOpaque = true
        window.hasShadow = false
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        window.isReleasedWhenClosed = false

        let view = ZoomOverlayView(frame: NSRect(origin: .zero, size: screen.frame.size))
        view.onClose = onClose
        view.configure(image: image, initialFocusScreenPoint: cursorLocation, screenFrame: screen.frame)
        window.contentView = view
        window.hostedView = view

        window.orderFrontRegardless()
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(view)
        return window
    }

    override var canBecomeKey: Bool { true }
}

private final class ZoomOverlayView: NSView {
    var onClose: (() -> Void)?

    private var image: CGImage?
    private var focusPointInImage: CGPoint = .zero
    private var zoomLevel: CGFloat = 2.5

    private var strokes: [[CGPoint]] = []
    private var currentStroke: [CGPoint] = []
    private var mouseDownPoint: NSPoint?
    private var isDragging = false

    func configure(image: CGImage, initialFocusScreenPoint: NSPoint, screenFrame: NSRect) {
        self.image = image
        let imageWidth = CGFloat(image.width)
        let imageHeight = CGFloat(image.height)
        let nx = (initialFocusScreenPoint.x - screenFrame.minX) / screenFrame.width
        let ny = 1 - (initialFocusScreenPoint.y - screenFrame.minY) / screenFrame.height
        focusPointInImage = CGPoint(x: nx * imageWidth, y: ny * imageHeight)
        needsDisplay = true
    }

    override var acceptsFirstResponder: Bool { true }

    override func mouseDown(with event: NSEvent) {
        mouseDownPoint = event.locationInWindow
        isDragging = false
        currentStroke = []
    }

    override func mouseDragged(with event: NSEvent) {
        guard let down = mouseDownPoint else { return }
        let current = event.locationInWindow
        if !isDragging, hypot(current.x - down.x, current.y - down.y) > 4 {
            isDragging = true
        }
        if isDragging {
            currentStroke.append(viewPointToImagePoint(current))
            needsDisplay = true
        }
    }

    override func mouseUp(with event: NSEvent) {
        if isDragging {
            if currentStroke.count > 1 {
                strokes.append(currentStroke)
            }
        } else {
            focusPointInImage = viewPointToImagePoint(event.locationInWindow)
        }
        currentStroke = []
        mouseDownPoint = nil
        isDragging = false
        needsDisplay = true
    }

    override func scrollWheel(with event: NSEvent) {
        zoomLevel = min(max(zoomLevel + event.scrollingDeltaY * 0.02, 1.0), 8.0)
        needsDisplay = true
    }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { // Escape
            onClose?()
        } else {
            super.keyDown(with: event)
        }
    }

    private func currentCropRect() -> CGRect {
        guard let image else { return .zero }
        let imageWidth = CGFloat(image.width)
        let imageHeight = CGFloat(image.height)
        let cropWidth = imageWidth / zoomLevel
        let cropHeight = imageHeight / zoomLevel
        let x = min(max(focusPointInImage.x - cropWidth / 2, 0), imageWidth - cropWidth)
        let y = min(max(focusPointInImage.y - cropHeight / 2, 0), imageHeight - cropHeight)
        return CGRect(x: x, y: y, width: cropWidth, height: cropHeight)
    }

    private func viewPointToImagePoint(_ viewPoint: NSPoint) -> CGPoint {
        let crop = currentCropRect()
        let nx = viewPoint.x / bounds.width
        let ny = 1 - (viewPoint.y / bounds.height)
        return CGPoint(x: crop.minX + nx * crop.width, y: crop.minY + ny * crop.height)
    }

    private func imagePointToViewPoint(_ imagePoint: CGPoint) -> NSPoint {
        let crop = currentCropRect()
        let nx = (imagePoint.x - crop.minX) / crop.width
        let ny = (imagePoint.y - crop.minY) / crop.height
        return NSPoint(x: nx * bounds.width, y: (1 - ny) * bounds.height)
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.black.setFill()
        bounds.fill()

        guard let image else { return }
        let crop = currentCropRect()
        guard let cropped = image.cropping(to: crop) else { return }
        NSImage(cgImage: cropped, size: NSSize(width: crop.width, height: crop.height)).draw(in: bounds)

        NSColor.systemRed.setStroke()
        for stroke in strokes + [currentStroke] where stroke.count > 1 {
            let path = NSBezierPath()
            path.lineWidth = 3
            path.lineCapStyle = .round
            path.lineJoinStyle = .round
            let points = stroke.map { imagePointToViewPoint($0) }
            path.move(to: points[0])
            for point in points.dropFirst() {
                path.line(to: point)
            }
            path.stroke()
        }
    }
}
