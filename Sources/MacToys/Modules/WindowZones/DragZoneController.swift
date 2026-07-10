import AppKit

/// Implements the signature FancyZones interaction: hold a modifier key
/// while dragging any window, see the active zone layout appear as an
/// overlay, and release over a zone to snap the window into it.
final class DragZoneController {
    var layout: ZoneLayout = .quarters
    var modifierFlag: NSEvent.ModifierFlags = .option

    private(set) var isRunning = false
    private var mouseMonitor: Any?

    private var isArmed = false
    private var draggedWindow: AXUIElement?
    private var overlay: ZoneOverlayWindow?
    private var currentScreen: NSScreen?
    private var currentZones: [CGRect] = [] // Cocoa (global) coordinates
    private var highlightedIndex: Int?

    func start() {
        guard !isRunning else { return }
        isRunning = true
        mouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .leftMouseDragged, .leftMouseUp]) { [weak self] event in
            self?.handle(event)
        }
    }

    func stop() {
        isRunning = false
        if let mouseMonitor { NSEvent.removeMonitor(mouseMonitor) }
        mouseMonitor = nil
        teardownOverlay()
        isArmed = false
        draggedWindow = nil
    }

    private func handle(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDown:
            draggedWindow = nil
            isArmed = false

        case .leftMouseDragged:
            guard event.modifierFlags.contains(modifierFlag) else {
                if isArmed { teardownOverlay(); isArmed = false }
                return
            }
            if !isArmed {
                guard let cgPoint = CGEvent(source: nil)?.location,
                      let window = AXWindowHelper.windowElement(atPoint: cgPoint),
                      AXWindowHelper.isMovable(window) else {
                    return
                }
                draggedWindow = window
                isArmed = true
            }
            updateOverlay(cocoaLocation: NSEvent.mouseLocation)

        case .leftMouseUp:
            if isArmed, let window = draggedWindow,
               let index = highlightedIndex, currentZones.indices.contains(index),
               let axFrame = AXWindowHelper.convertCocoaRectToAX(currentZones[index]) {
                AXWindowHelper.setFrame(axFrame, for: window)
            }
            teardownOverlay()
            isArmed = false
            draggedWindow = nil

        default:
            break
        }
    }

    private func updateOverlay(cocoaLocation: CGPoint) {
        let screen = NSScreen.screens.first { $0.frame.contains(cocoaLocation) } ?? currentScreen ?? NSScreen.main
        guard let screen else { return }

        // Compare by stable display ID, not object identity: NSScreen.screens
        // is not guaranteed to hand back the same instance every call, so a
        // `!==` check could misfire on every drag-moved event and tear down
        // and recreate the overlay window dozens of times per second.
        if displayID(of: screen) != displayID(of: currentScreen) || overlay == nil {
            overlay?.orderOut(nil)
            currentScreen = screen
            let window = ZoneOverlayWindow(screen: screen)
            window.orderFrontRegardless()
            overlay = window
        }

        // Always recompute from the live `layout` setting rather than reusing
        // a cached value, so a layout change is never left showing stale
        // zones from whatever was active when the overlay window was created.
        currentZones = layout.zones(in: screen.visibleFrame)

        let localZones = currentZones.map {
            CGRect(x: $0.minX - screen.frame.minX, y: $0.minY - screen.frame.minY, width: $0.width, height: $0.height)
        }
        let localPoint = CGPoint(x: cocoaLocation.x - screen.frame.minX, y: cocoaLocation.y - screen.frame.minY)
        highlightedIndex = localZones.firstIndex { $0.contains(localPoint) }
        overlay?.update(zones: localZones, highlighted: highlightedIndex)
    }

    private func displayID(of screen: NSScreen?) -> CGDirectDisplayID? {
        guard let screen else { return nil }
        return screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID
    }

    private func teardownOverlay() {
        overlay?.orderOut(nil)
        overlay = nil
        currentScreen = nil
        currentZones = []
        highlightedIndex = nil
    }
}
