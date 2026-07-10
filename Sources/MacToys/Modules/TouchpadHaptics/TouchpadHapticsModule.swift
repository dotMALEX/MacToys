import SwiftUI

final class TouchpadHapticsModule: BaseModule, ObservableObject {
    private let monitor = HapticMonitor()

    @Published var scrollSensitivity: HapticMonitor.Sensitivity {
        didSet {
            monitor.scrollSensitivity = scrollSensitivity
            UserDefaults.standard.set(scrollSensitivity.rawValue, forKey: "touchpadHaptics.scrollSensitivity")
        }
    }
    @Published var zoomSensitivity: HapticMonitor.Sensitivity {
        didSet {
            monitor.zoomSensitivity = zoomSensitivity
            UserDefaults.standard.set(zoomSensitivity.rawValue, forKey: "touchpadHaptics.zoomSensitivity")
        }
    }
    @Published var feedbackLevel: HapticMonitor.FeedbackLevel {
        didSet {
            monitor.feedbackLevel = feedbackLevel
            UserDefaults.standard.set(feedbackLevel.rawValue, forKey: "touchpadHaptics.feedbackLevel")
        }
    }

    init() {
        let defaults = UserDefaults.standard
        scrollSensitivity = HapticMonitor.Sensitivity(rawValue: defaults.integer(forKey: "touchpadHaptics.scrollSensitivity")) ?? .medium
        zoomSensitivity = HapticMonitor.Sensitivity(rawValue: defaults.integer(forKey: "touchpadHaptics.zoomSensitivity")) ?? .medium
        feedbackLevel = HapticMonitor.FeedbackLevel(rawValue: defaults.integer(forKey: "touchpadHaptics.feedbackLevel")) ?? .medium

        super.init(id: "touchpadHaptics", name: "Touchpad Haptics",
                    summary: "Taptic Engine clicks for trackpad scroll and pinch-zoom gestures, like a physical scroll wheel.",
                    iconSystemName: "hand.tap")

        monitor.scrollSensitivity = scrollSensitivity
        monitor.zoomSensitivity = zoomSensitivity
        monitor.feedbackLevel = feedbackLevel
    }

    override func start() { monitor.start() }
    override func stop() { monitor.stop() }

    override func makeSettingsView() -> AnyView {
        AnyView(TouchpadHapticsSettingsView(module: self))
    }
}
