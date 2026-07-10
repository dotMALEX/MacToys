import AppKit
import ApplicationServices

/// Watches trackpad scroll and magnify (pinch-zoom) gestures system-wide and
/// converts finger travel distance into discrete Taptic Engine "clicks",
/// similar to the detents of a physical scroll wheel.
///
/// Ported from the standalone TrackpadHaptics project.
final class HapticMonitor {

    enum Sensitivity: Int, CaseIterable {
        case low, medium, high

        var scrollStep: CGFloat {
            switch self {
            case .low: return 90
            case .medium: return 55
            case .high: return 30
            }
        }

        var zoomStep: CGFloat {
            switch self {
            case .low: return 0.35
            case .medium: return 0.22
            case .high: return 0.12
            }
        }

        var label: String {
            switch self {
            case .low: return "Low"
            case .medium: return "Medium"
            case .high: return "High"
            }
        }
    }

    /// macOS only exposes three discrete Taptic Engine patterns publicly —
    /// there is no continuous amplitude/intensity control. A "feedback
    /// level" setting maps onto these three tiers rather than a true
    /// continuous strength.
    enum FeedbackLevel: Int, CaseIterable {
        case soft, medium, strong

        var label: String {
            switch self {
            case .soft: return "Soft"
            case .medium: return "Medium"
            case .strong: return "Strong"
            }
        }

        var pattern: NSHapticFeedbackManager.FeedbackPattern {
            switch self {
            case .soft: return .alignment
            case .medium: return .generic
            case .strong: return .levelChange
            }
        }

        var oneStronger: FeedbackLevel {
            FeedbackLevel(rawValue: min(rawValue + 1, FeedbackLevel.strong.rawValue))!
        }

        /// Number of rapid-fire pulses used to stand in for amplitude, since
        /// NSHapticFeedbackManager has no volume/intensity control.
        var pulseCount: Int {
            switch self {
            case .soft: return 1
            case .medium: return 3
            case .strong: return 7
            }
        }

        private static let pulseSpacing: TimeInterval = 0.015

        func fire(using performer: NSHapticFeedbackPerformer = NSHapticFeedbackManager.defaultPerformer) {
            for i in 0..<pulseCount {
                let delay = Double(i) * Self.pulseSpacing
                if delay == 0 {
                    performer.perform(pattern, performanceTime: .now)
                } else {
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        performer.perform(self.pattern, performanceTime: .now)
                    }
                }
            }
        }
    }

    var scrollSensitivity: Sensitivity = .medium
    var zoomSensitivity: Sensitivity = .medium
    var feedbackLevel: FeedbackLevel = .medium

    private(set) var isRunning = false

    private var globalMonitor: Any?
    private var localMonitor: Any?

    private var scrollAccumulator: CGFloat = 0
    private var zoomAccumulator: CGFloat = 0

    private let performer = NSHapticFeedbackManager.defaultPerformer

    func start() {
        guard !isRunning else { return }
        isRunning = true

        let mask: NSEvent.EventTypeMask = [.scrollWheel, .magnify]

        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self] event in
            self?.handle(event)
        }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            self?.handle(event)
            return event
        }
    }

    func stop() {
        isRunning = false
        if let globalMonitor { NSEvent.removeMonitor(globalMonitor) }
        if let localMonitor { NSEvent.removeMonitor(localMonitor) }
        globalMonitor = nil
        localMonitor = nil
        scrollAccumulator = 0
        zoomAccumulator = 0
    }

    private func handle(_ event: NSEvent) {
        switch event.type {
        case .scrollWheel:
            handleScroll(event)
        case .magnify:
            handleMagnify(event)
        default:
            break
        }
    }

    private func handleScroll(_ event: NSEvent) {
        // Ignore inertial "flick" scrolling so haptics track the fingers,
        // not the momentum animation that continues after they lift.
        if event.momentumPhase != [] {
            return
        }

        if event.phase == .began {
            scrollAccumulator = 0
        }
        if event.phase == .ended || event.phase == .cancelled {
            scrollAccumulator = 0
            return
        }

        guard event.hasPreciseScrollingDeltas else {
            tickScroll()
            return
        }

        scrollAccumulator += abs(event.scrollingDeltaX) + abs(event.scrollingDeltaY)

        let step = scrollSensitivity.scrollStep
        while scrollAccumulator >= step {
            scrollAccumulator -= step
            tickScroll()
        }
    }

    private func handleMagnify(_ event: NSEvent) {
        if event.phase == .began {
            zoomAccumulator = 0
        }
        if event.phase == .ended || event.phase == .cancelled {
            zoomAccumulator = 0
            return
        }

        zoomAccumulator += abs(event.magnification)

        let step = zoomSensitivity.zoomStep
        while zoomAccumulator >= step {
            zoomAccumulator -= step
            tickZoom()
        }
    }

    private func tickScroll() {
        feedbackLevel.fire(using: performer)
    }

    private func tickZoom() {
        feedbackLevel.oneStronger.fire(using: performer)
    }
}
