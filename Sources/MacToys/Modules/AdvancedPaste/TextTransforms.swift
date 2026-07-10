import Foundation

/// Pure text transforms applied to whatever's on the clipboard. Each takes
/// the clipboard's plain-text contents and returns the version that gets
/// written back before the synthesized paste.
enum TextTransforms {
    static func plainText(_ s: String) -> String { s }

    static func trimmed(_ s: String) -> String {
        s.split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func uppercase(_ s: String) -> String { s.uppercased() }
    static func lowercase(_ s: String) -> String { s.lowercased() }
    static func titleCase(_ s: String) -> String { s.capitalized }

    static func singleLine(_ s: String) -> String {
        s.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    static func bulletedList(_ s: String) -> String {
        s.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .map { "- \($0)" }
            .joined(separator: "\n")
    }

    /// Returns nil if the text isn't valid JSON, so callers can decide
    /// whether to offer this option at all.
    static func prettyJSON(_ s: String) -> String? {
        guard let data = s.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data),
              let pretty = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]),
              let result = String(data: pretty, encoding: .utf8) else {
            return nil
        }
        return result
    }
}
