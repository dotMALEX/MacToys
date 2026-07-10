import Foundation

/// Installs a one-line "source ~/.mactoys_env" hook into ~/.zshrc (guarded
/// by its own marker comments, distinct from Command Not Found's, so both
/// can coexist), then manages ~/.mactoys_env's content directly — switching
/// the active profile just rewrites that file, without touching .zshrc
/// again after the initial install.
enum EnvFileWriter {
    static let beginMarker = "# >>> MacToys environment variables >>>"
    static let endMarker = "# <<< MacToys environment variables <<<"

    private static var zshrcURL: URL {
        URL(fileURLWithPath: NSHomeDirectory() + "/.zshrc")
    }

    private static var envFileURL: URL {
        URL(fileURLWithPath: NSHomeDirectory() + "/.mactoys_env")
    }

    private static var sourceBlock: String {
        """
        \(beginMarker)
        # Managed by MacToys > Environment Variables. Disable the module to remove.
        [ -f "$HOME/.mactoys_env" ] && source "$HOME/.mactoys_env"
        \(endMarker)
        """
    }

    static func install() {
        var contents = (try? String(contentsOf: zshrcURL, encoding: .utf8)) ?? ""
        guard !contents.contains(beginMarker) else { return }
        if !contents.isEmpty && !contents.hasSuffix("\n") {
            contents += "\n"
        }
        contents += "\n\(sourceBlock)\n"
        try? contents.write(to: zshrcURL, atomically: true, encoding: .utf8)
    }

    static func uninstall() {
        if var contents = try? String(contentsOf: zshrcURL, encoding: .utf8),
           let beginRange = contents.range(of: beginMarker),
           let endRange = contents.range(of: endMarker, range: beginRange.upperBound..<contents.endIndex) {
            var removeRange = beginRange.lowerBound..<endRange.upperBound
            if removeRange.upperBound < contents.endIndex, contents[removeRange.upperBound] == "\n" {
                removeRange = removeRange.lowerBound..<contents.index(after: removeRange.upperBound)
            }
            contents.removeSubrange(removeRange)
            try? contents.write(to: zshrcURL, atomically: true, encoding: .utf8)
        }
        try? FileManager.default.removeItem(at: envFileURL)
    }

    static func writeActiveVariables(_ variables: [EnvVariable]) {
        let lines = variables
            .filter { !$0.key.trimmingCharacters(in: .whitespaces).isEmpty }
            .map { "export \($0.key.trimmingCharacters(in: .whitespaces))=\(quoted($0.value))" }
        let content = lines.isEmpty ? "" : lines.joined(separator: "\n") + "\n"
        try? content.write(to: envFileURL, atomically: true, encoding: .utf8)
    }

    private static func quoted(_ value: String) -> String {
        let escaped = value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
        return "\"\(escaped)\""
    }
}
