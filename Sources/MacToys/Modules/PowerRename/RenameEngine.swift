import Foundation

struct RenamePreviewItem: Identifiable {
    let id = UUID()
    let originalPath: String
    var newName: String

    var originalName: String { URL(fileURLWithPath: originalPath).lastPathComponent }
}

enum RenameEngine {
    static func computeNewName(original: String, search: String, replace: String, useRegex: Bool) -> String {
        guard !search.isEmpty else { return original }

        if useRegex {
            guard let regex = try? NSRegularExpression(pattern: search) else { return original }
            let range = NSRange(original.startIndex..., in: original)
            return regex.stringByReplacingMatches(in: original, range: range, withTemplate: replace)
        }
        return original.replacingOccurrences(of: search, with: replace)
    }

    static func performRename(_ items: [RenamePreviewItem]) -> (succeeded: Int, failed: Int) {
        var succeeded = 0
        var failed = 0
        for item in items where item.newName != item.originalName && !item.newName.isEmpty {
            let originalURL = URL(fileURLWithPath: item.originalPath)
            let newURL = originalURL.deletingLastPathComponent().appendingPathComponent(item.newName)
            do {
                try FileManager.default.moveItem(at: originalURL, to: newURL)
                succeeded += 1
            } catch {
                DebugLog.write("PowerRename: failed to rename \(item.originalPath): \(error)")
                failed += 1
            }
        }
        return (succeeded, failed)
    }
}
