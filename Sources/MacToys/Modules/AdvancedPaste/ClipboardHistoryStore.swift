import AppKit

/// Polls NSPasteboard for text changes while Advanced Paste is enabled and
/// keeps a small in-memory (never persisted to disk) history of recent
/// copies — clipboard contents can carry passwords or other sensitive text,
/// so this intentionally doesn't survive a relaunch.
final class ClipboardHistoryStore {
    private(set) var items: [String] = []

    private let maxItems = 25
    private var lastChangeCount: Int
    private var timer: Timer?

    init() {
        lastChangeCount = NSPasteboard.general.changeCount
    }

    func start() {
        guard timer == nil else { return }
        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.poll()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func poll() {
        let pasteboard = NSPasteboard.general
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount

        guard let text = pasteboard.string(forType: .string)?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else {
            return
        }

        items.removeAll { $0 == text }
        items.insert(text, at: 0)
        if items.count > maxItems {
            items.removeLast(items.count - maxItems)
        }
    }
}
