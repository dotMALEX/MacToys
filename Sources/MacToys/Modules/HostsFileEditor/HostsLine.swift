import Foundation

/// One line of /etc/hosts, preserved in its original file order. Lines that
/// parse as an "IP hostname [# comment]" entry (active or already commented
/// out) become editable `.entry` rows; everything else (blank lines, plain
/// comments, malformed lines) is kept verbatim as `.other` so editing never
/// loses or reorders content the UI doesn't understand.
struct HostsLine: Identifiable {
    let id = UUID()
    var raw: String
    var kind: Kind

    enum Kind {
        case entry(ip: String, hostname: String, comment: String, enabled: Bool)
        case other
    }
}

enum HostsLineParser {
    static func parse(_ content: String) -> [HostsLine] {
        content.components(separatedBy: "\n").map(parseLine)
    }

    static func serialize(_ lines: [HostsLine]) -> String {
        lines.map(serializeLine).joined(separator: "\n")
    }

    static func parseLine(_ line: String) -> HostsLine {
        let trimmed = line.trimmingCharacters(in: .whitespaces)

        if trimmed.hasPrefix("#") {
            let afterHash = String(trimmed.dropFirst()).trimmingCharacters(in: .whitespaces)
            if let (ip, hostname, comment) = tryParseEntry(afterHash) {
                return HostsLine(raw: line, kind: .entry(ip: ip, hostname: hostname, comment: comment, enabled: false))
            }
            return HostsLine(raw: line, kind: .other)
        }

        if let (ip, hostname, comment) = tryParseEntry(trimmed) {
            return HostsLine(raw: line, kind: .entry(ip: ip, hostname: hostname, comment: comment, enabled: true))
        }
        return HostsLine(raw: line, kind: .other)
    }

    private static func tryParseEntry(_ text: String) -> (ip: String, hostname: String, comment: String)? {
        guard !text.isEmpty else { return nil }

        var main = text
        var comment = ""
        if let hashIndex = text.firstIndex(of: "#") {
            main = String(text[text.startIndex..<hashIndex]).trimmingCharacters(in: .whitespaces)
            comment = String(text[text.index(after: hashIndex)...]).trimmingCharacters(in: .whitespaces)
        }

        let parts = main.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
        guard parts.count >= 2 else { return nil }
        let ip = parts[0]
        guard ip.contains(".") || ip.contains(":") else { return nil }
        let hostname = parts[1...].joined(separator: " ")
        return (ip, hostname, comment)
    }

    private static func serializeLine(_ line: HostsLine) -> String {
        guard case .entry(let ip, let hostname, let comment, let enabled) = line.kind else {
            return line.raw
        }
        var text = "\(ip)\t\(hostname)"
        if !comment.isEmpty {
            text += " # \(comment)"
        }
        return enabled ? text : "# \(text)"
    }
}
