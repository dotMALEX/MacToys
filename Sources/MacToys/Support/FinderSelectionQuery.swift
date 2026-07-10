import AppKit

enum FinderSelectionResult {
    case path(String)
    case noSelection
    case notAuthorized
    case otherError(String)
}

enum FinderPathsResult {
    case paths([String])
    case noSelection
    case notAuthorized
    case otherError(String)
}

enum FinderFolderResult {
    case path(String)
    case unavailable
    case notAuthorized
    case otherError(String)
}

/// Asks Finder (via Apple Events) about its current selection or the
/// frontmost window's target folder. The first call triggers the standard
/// "MacToys wants to control Finder" Automation permission prompt — a TCC
/// category separate from Accessibility/Input Monitoring/Screen Recording,
/// and gated by the `NSAppleEventsUsageDescription` Info.plist key. If that
/// prompt is dismissed rather than answered, or denied, Finder returns "Not
/// authorized" on every subsequent call until the user flips it on manually
/// in System Settings > Privacy & Security > Automation.
enum FinderSelectionQuery {
    static func selectedPath() -> FinderSelectionResult {
        let source = """
        tell application "Finder"
            if (count of (selection as list)) is 0 then return ""
            set theItem to item 1 of (selection as alias list)
            return POSIX path of theItem
        end tell
        """
        guard let script = NSAppleScript(source: source) else {
            return .otherError("Could not compile the Finder selection script.")
        }

        var errorDict: NSDictionary?
        let result = script.executeAndReturnError(&errorDict)
        if let errorDict {
            if isAuthorizationError(errorDict) { return .notAuthorized }
            return .otherError(message(from: errorDict))
        }

        let path = result.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let path, !path.isEmpty else { return .noSelection }
        return .path(path)
    }

    static func selectedPaths() -> FinderPathsResult {
        let source = """
        tell application "Finder"
            set thePaths to {}
            repeat with anItem in (selection as alias list)
                set end of thePaths to POSIX path of anItem
            end repeat
            return thePaths
        end tell
        """
        guard let script = NSAppleScript(source: source) else {
            return .otherError("Could not compile the Finder selection script.")
        }

        var errorDict: NSDictionary?
        let result = script.executeAndReturnError(&errorDict)
        if let errorDict {
            if isAuthorizationError(errorDict) { return .notAuthorized }
            return .otherError(message(from: errorDict))
        }

        var paths: [String] = []
        if result.numberOfItems > 0 {
            for i in 1...result.numberOfItems {
                if let item = result.atIndex(i)?.stringValue {
                    paths.append(item)
                }
            }
        }
        return paths.isEmpty ? .noSelection : .paths(paths)
    }

    static func frontmostFolderPath() -> FinderFolderResult {
        let source = """
        tell application "Finder"
            if (count of windows) is 0 then return ""
            return POSIX path of (target of front window as alias)
        end tell
        """
        guard let script = NSAppleScript(source: source) else {
            return .otherError("Could not compile the Finder folder script.")
        }

        var errorDict: NSDictionary?
        let result = script.executeAndReturnError(&errorDict)
        if let errorDict {
            if isAuthorizationError(errorDict) { return .notAuthorized }
            return .otherError(message(from: errorDict))
        }

        let path = result.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let path, !path.isEmpty else { return .unavailable }
        return .path(path)
    }

    // MARK: - Error helpers

    private static func isAuthorizationError(_ errorDict: NSDictionary) -> Bool {
        DebugLog.write("FinderSelectionQuery: AppleScript error: \(errorDict)")
        let number = errorDict["NSAppleScriptErrorNumber"] as? Int
        return number == -1743 || message(from: errorDict).localizedCaseInsensitiveContains("not authorized")
    }

    private static func message(from errorDict: NSDictionary) -> String {
        errorDict["NSAppleScriptErrorBriefMessage"] as? String ?? "Unknown error"
    }
}
