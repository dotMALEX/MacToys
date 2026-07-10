import Foundation

/// Installs/removes a `command_not_found_handler` block in ~/.zshrc,
/// guarded by marker comments so it can be cleanly added or removed without
/// touching anything else the user has in that file.
enum ZshHookInstaller {
    static let beginMarker = "# >>> MacToys command-not-found >>>"
    static let endMarker = "# <<< MacToys command-not-found <<<"

    private static var zshrcURL: URL {
        URL(fileURLWithPath: NSHomeDirectory() + "/.zshrc")
    }

    private static let hookBlock = #"""
    # >>> MacToys command-not-found >>>
    # Suggests a Homebrew package to install when a command isn't found.
    # Disable "Command Not Found" in MacToys to remove this block.
    command_not_found_handler() {
        local cmd="$1"
        echo "zsh: command not found: $cmd"
        if command -v brew >/dev/null 2>&1; then
            local matches
            matches=$(brew search --formula "/^${cmd}$/" 2>/dev/null)
            if [ -z "$matches" ]; then
                matches=$(brew search "$cmd" 2>/dev/null | head -5)
            fi
            if [ -n "$matches" ]; then
                echo ""
                echo "Possibly available via Homebrew:"
                echo "$matches" | sed 's/^/  brew install /'
            fi
        fi
        return 127
    }
    # <<< MacToys command-not-found <<<
    """#

    static var isInstalled: Bool {
        guard let contents = try? String(contentsOf: zshrcURL, encoding: .utf8) else { return false }
        return contents.contains(beginMarker)
    }

    static func install() {
        var contents = (try? String(contentsOf: zshrcURL, encoding: .utf8)) ?? ""
        guard !contents.contains(beginMarker) else { return }
        if !contents.isEmpty && !contents.hasSuffix("\n") {
            contents += "\n"
        }
        contents += "\n\(hookBlock)\n"
        try? contents.write(to: zshrcURL, atomically: true, encoding: .utf8)
    }

    static func uninstall() {
        guard var contents = try? String(contentsOf: zshrcURL, encoding: .utf8),
              let beginRange = contents.range(of: beginMarker),
              let endRange = contents.range(of: endMarker, range: beginRange.upperBound..<contents.endIndex) else {
            return
        }
        var removeRange = beginRange.lowerBound..<endRange.upperBound
        if removeRange.upperBound < contents.endIndex, contents[removeRange.upperBound] == "\n" {
            removeRange = removeRange.lowerBound..<contents.index(after: removeRange.upperBound)
        }
        contents.removeSubrange(removeRange)
        try? contents.write(to: zshrcURL, atomically: true, encoding: .utf8)
    }
}
