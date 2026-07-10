import AppKit
import ApplicationServices

/// Hold the modifier and left-drag anywhere inside a window to move it, or
/// right-drag to resize it — matching the GNOME/Linux "Alt+drag" convention,
/// but using ⌃⌘ since Window Zones already owns plain ⌥+drag for its zone
/// overlay. Everything here works in AX/Quartz coordinates throughout (both
/// `CGEvent.location` and `AXWindowHelper.frame` share that space), so no
/// Cocoa-coordinate conversion is needed, unlike the zone-snapping code.
///
/// Uses a non-blocking global monitor rather than an event tap, so the app
/// under the cursor still receives the raw click/drag alongside the move —
/// an accepted trade-off shared by every similar utility (Moom,
/// BetterTouchTool, etc.) that doesn't swallow system-wide input.
final class GrabAndMoveController {
    var modifierFlag: NSEvent.ModifierFlags = [.control, .command]

    private(set) var isRunning = false
    private var mouseMonitor: Any?

    private var moveTarget: AXUIElement?
    private var moveStartMouseLocation: CGPoint = .zero
    private var moveStartWindowOrigin: CGPoint = .zero

    private var resizeTarget: AXUIElement?
    private var resizeStartMouseLocation: CGPoint = .zero
    private var resizeStartWindowSize: CGSize = .zero

    func start() {
        guard !isRunning else { return }
        isRunning = true
        mouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: [
            .leftMouseDown, .leftMouseDragged, .leftMouseUp,
            .rightMouseDown, .rightMouseDragged, .rightMouseUp,
        ]) { [weak self] event in
            self?.handle(event)
        }
    }

    func stop() {
        isRunning = false
        if let mouseMonitor { NSEvent.removeMonitor(mouseMonitor) }
        mouseMonitor = nil
        moveTarget = nil
        resizeTarget = nil
    }

    private func handle(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDown:
            guard event.modifierFlags.contains(modifierFlag) else { return }
            beginMove()
        case .leftMouseDragged:
            guard moveTarget != nil else { return }
            continueMove()
        case .leftMouseUp:
            moveTarget = nil

        case .rightMouseDown:
            guard event.modifierFlags.contains(modifierFlag) else { return }
            beginResize()
        case .rightMouseDragged:
            guard resizeTarget != nil else { return }
            continueResize()
        case .rightMouseUp:
            resizeTarget = nil

        default:
            break
        }
    }

    private func beginMove() {
        guard let point = CGEvent(source: nil)?.location,
              let window = AXWindowHelper.windowElement(atPoint: point),
              AXWindowHelper.isMovable(window),
              let frame = AXWindowHelper.frame(of: window) else {
            return
        }
        moveTarget = window
        moveStartMouseLocation = point
        moveStartWindowOrigin = frame.origin
    }

    private func continueMove() {
        guard let window = moveTarget,
              let point = CGEvent(source: nil)?.location,
              let size = AXWindowHelper.frame(of: window)?.size else {
            return
        }
        let newOrigin = CGPoint(
            x: moveStartWindowOrigin.x + (point.x - moveStartMouseLocation.x),
            y: moveStartWindowOrigin.y + (point.y - moveStartMouseLocation.y)
        )
        AXWindowHelper.setFrame(CGRect(origin: newOrigin, size: size), for: window)
    }

    private func beginResize() {
        guard let point = CGEvent(source: nil)?.location,
              let window = AXWindowHelper.windowElement(atPoint: point),
              AXWindowHelper.isMovable(window),
              let frame = AXWindowHelper.frame(of: window) else {
            return
        }
        resizeTarget = window
        resizeStartMouseLocation = point
        resizeStartWindowSize = frame.size
    }

    private func continueResize() {
        guard let window = resizeTarget,
              let point = CGEvent(source: nil)?.location,
              let origin = AXWindowHelper.frame(of: window)?.origin else {
            return
        }
        let newSize = CGSize(
            width: max(resizeStartWindowSize.width + (point.x - resizeStartMouseLocation.x), 200),
            height: max(resizeStartWindowSize.height + (point.y - resizeStartMouseLocation.y), 150)
        )
        AXWindowHelper.setFrame(CGRect(origin: origin, size: newSize), for: window)
    }
}
