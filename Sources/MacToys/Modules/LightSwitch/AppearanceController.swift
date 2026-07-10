import AppKit

enum AppearanceController {
    static func setDarkMode(_ enabled: Bool) {
        let script = "tell application \"System Events\" to tell appearance preferences to set dark mode to \(enabled ? "true" : "false")"
        guard let appleScript = NSAppleScript(source: script) else { return }
        var errorDict: NSDictionary?
        appleScript.executeAndReturnError(&errorDict)
        if let errorDict {
            DebugLog.write("LightSwitch: AppleScript error: \(errorDict)")
        }
    }

    /// UserDefaults.standard falls back to NSGlobalDomain for keys the app
    /// hasn't set itself, which is the standard way to read the system-wide
    /// appearance without needing System Events for a plain read.
    static func isDarkMode() -> Bool {
        UserDefaults.standard.string(forKey: "AppleInterfaceStyle") == "Dark"
    }
}
