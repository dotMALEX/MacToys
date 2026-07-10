import AppKit

/// Named virtual keycodes used for hotkey registration (US ANSI layout,
/// but arrow/letter positions are layout-independent for QWERTY-derived
/// layouts, which covers the vast majority of users).
enum KeyCode {
    static let leftArrow: CGKeyCode = 123
    static let rightArrow: CGKeyCode = 124
    static let downArrow: CGKeyCode = 125
    static let upArrow: CGKeyCode = 126
    static let u: CGKeyCode = 32
    static let i: CGKeyCode = 34
    static let j: CGKeyCode = 38
    static let k: CGKeyCode = 40
    static let v: CGKeyCode = 9
    static let t: CGKeyCode = 17
    static let space: CGKeyCode = 49
    static let c: CGKeyCode = 8
    static let p: CGKeyCode = 35
    static let l: CGKeyCode = 37
    static let r: CGKeyCode = 15
    static let m: CGKeyCode = 46
    static let q: CGKeyCode = 12
    static let n: CGKeyCode = 45
    static let e: CGKeyCode = 14
    static let g: CGKeyCode = 5
    static let w: CGKeyCode = 13
    static let z: CGKeyCode = 6
}

/// Registers global keyboard shortcuts via a CGEventTap, so they can be
/// consumed (swallowed) before reaching the focused app — a plain
/// NSEvent global monitor cannot prevent the keystroke from also being
/// delivered elsewhere. Requires Accessibility permission; silently does
/// nothing if that permission hasn't been granted.
final class HotkeyManager {
    typealias Handler = () -> Void

    private struct Binding {
        let keyCode: CGKeyCode
        let flags: CGEventFlags
        let handler: Handler
    }

    private static let relevantFlags: CGEventFlags = [.maskShift, .maskControl, .maskAlternate, .maskCommand]

    private var bindings: [Binding] = []
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?

    func register(keyCode: CGKeyCode, modifiers: CGEventFlags, handler: @escaping Handler) {
        bindings.append(Binding(keyCode: keyCode, flags: modifiers, handler: handler))
    }

    func start() {
        guard eventTap == nil else { return }

        Permissions.requestInputMonitoringIfNeeded()

        let mask = CGEventMask(1 << CGEventType.keyDown.rawValue)
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: { _, type, event, refcon in
                guard let refcon else { return Unmanaged.passUnretained(event) }
                let manager = Unmanaged<HotkeyManager>.fromOpaque(refcon).takeUnretainedValue()
                return manager.handle(type: type, event: event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            DebugLog.write("HotkeyManager: tapCreate failed (Accessibility permission likely missing)")
            return
        }

        eventTap = tap
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        runLoopSource = source
        CFRunLoopAddSource(CFRunLoopGetCurrent(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
    }

    func stop() {
        if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: false) }
        if let source = runLoopSource { CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes) }
        eventTap = nil
        runLoopSource = nil
    }

    private func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
            return Unmanaged.passUnretained(event)
        }
        guard type == .keyDown else { return Unmanaged.passUnretained(event) }

        let keyCode = CGKeyCode(event.getIntegerValueField(.keyboardEventKeycode))
        let flags = event.flags.intersection(Self.relevantFlags)

        for binding in bindings where binding.keyCode == keyCode && binding.flags == flags {
            let handler = binding.handler
            DispatchQueue.main.async { handler() }
            return nil // Swallow so it doesn't also reach the focused app.
        }
        return Unmanaged.passUnretained(event)
    }
}
