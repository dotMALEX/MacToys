import AppKit

/// Tapping Control twice quickly (with no other modifier held) flashes a
/// ring around the cursor. Detected via `.flagsChanged` transitions rather
/// than a keyDown hotkey, since bare modifier taps don't generate keyDown.
final class FindMyMouseController {
    private var monitor: Any?
    private var wasControlPressed = false
    private var lastControlDownTime: Date?

    func start() {
        guard monitor == nil else { return }
        monitor = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            self?.handle(event)
        }
    }

    func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
    }

    private func handle(_ event: NSEvent) {
        let isControlPressed = event.modifierFlags.contains(.control)
        guard isControlPressed != wasControlPressed else { return }
        wasControlPressed = isControlPressed
        guard isControlPressed else { return }

        let otherModifiers = event.modifierFlags.intersection([.shift, .command, .option])
        guard otherModifiers.isEmpty else {
            lastControlDownTime = nil
            return
        }

        let now = Date()
        if let last = lastControlDownTime, now.timeIntervalSince(last) < 0.4 {
            FindMyMouseOverlay.flash()
            lastControlDownTime = nil
        } else {
            lastControlDownTime = now
        }
    }
}
