import AppKit

enum HostsFileError: Error, LocalizedError {
    case scriptCompileFailed
    case writeFailed(String)

    var errorDescription: String? {
        switch self {
        case .scriptCompileFailed: return "Could not prepare the save script."
        case .writeFailed(let message): return message
        }
    }
}

/// /etc/hosts is owned by root, so writing it needs elevation. Rather than
/// building a full privileged-helper-tool (SMJobBless, its own XPC service
/// and code signing requirements), this uses AppleScript's built-in
/// "do shell script ... with administrator privileges" — the same one-off
/// elevation prompt (Touch ID / admin password) many small Mac utilities
/// rely on instead of a persistent helper.
enum HostsFileWriter {
    static let path = "/etc/hosts"

    static func read() -> String {
        (try? String(contentsOfFile: path, encoding: .utf8)) ?? ""
    }

    static func write(_ content: String) throws {
        let tempURL = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("mactoys_hosts_\(UUID().uuidString).tmp")
        try content.write(to: tempURL, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        guard let script = NSAppleScript(source: """
        do shell script "cp '\(tempURL.path)' /etc/hosts && chmod 644 /etc/hosts" with administrator privileges
        """) else {
            throw HostsFileError.scriptCompileFailed
        }

        var errorDict: NSDictionary?
        script.executeAndReturnError(&errorDict)
        if let errorDict {
            let message = errorDict["NSAppleScriptErrorBriefMessage"] as? String ?? "Unknown error"
            throw HostsFileError.writeFailed(message)
        }
    }
}
