import CoreGraphics

/// Synthesizes a Cmd+V keystroke so a transformed clipboard can be pasted
/// straight into whatever app was frontmost when the hotkey fired. Posting
/// synthetic input system-wide requires the same Accessibility trust used
/// elsewhere in the app.
enum KeystrokeSynthesizer {
    static func sendCommandV() {
        let source = CGEventSource(stateID: .hidSystemState)
        guard let down = CGEvent(keyboardEventSource: source, virtualKey: KeyCode.v, keyDown: true),
              let up = CGEvent(keyboardEventSource: source, virtualKey: KeyCode.v, keyDown: false) else {
            return
        }
        down.flags = .maskCommand
        up.flags = .maskCommand
        down.post(tap: .cgSessionEventTap)
        up.post(tap: .cgSessionEventTap)
    }
}
