import Foundation
import SwiftUI

final class LightSwitchModule: BaseModule, ObservableObject {
    @Published var lightTime: Date {
        didSet { UserDefaults.standard.set(lightTime, forKey: "lightSwitch.lightTime") }
    }
    @Published var darkTime: Date {
        didSet { UserDefaults.standard.set(darkTime, forKey: "lightSwitch.darkTime") }
    }

    private var timer: Timer?

    init() {
        let calendar = Calendar.current
        lightTime = (UserDefaults.standard.object(forKey: "lightSwitch.lightTime") as? Date)
            ?? calendar.date(bySettingHour: 7, minute: 0, second: 0, of: Date())!
        darkTime = (UserDefaults.standard.object(forKey: "lightSwitch.darkTime") as? Date)
            ?? calendar.date(bySettingHour: 19, minute: 0, second: 0, of: Date())!

        super.init(id: "lightSwitch", name: "Light Switch",
                    summary: "Switch between light and dark appearance on a schedule.",
                    iconSystemName: "circle.lefthalf.filled")
    }

    override func start() {
        applyForCurrentTime()
        let scheduledTimer = Timer(timeInterval: 60, repeats: true) { [weak self] _ in
            self?.applyForCurrentTime()
        }
        RunLoop.main.add(scheduledTimer, forMode: .common)
        timer = scheduledTimer
    }

    override func stop() {
        timer?.invalidate()
        timer = nil
    }

    override func makeSettingsView() -> AnyView {
        AnyView(LightSwitchSettingsView(module: self))
    }

    private func applyForCurrentTime() {
        let calendar = Calendar.current
        guard let nowMinutes = minutes(calendar.dateComponents([.hour, .minute], from: Date())),
              let lightMinutes = minutes(calendar.dateComponents([.hour, .minute], from: lightTime)),
              let darkMinutes = minutes(calendar.dateComponents([.hour, .minute], from: darkTime)) else {
            return
        }

        let shouldBeDark: Bool
        if lightMinutes < darkMinutes {
            shouldBeDark = !(nowMinutes >= lightMinutes && nowMinutes < darkMinutes)
        } else {
            shouldBeDark = nowMinutes >= darkMinutes && nowMinutes < lightMinutes
        }

        if shouldBeDark != AppearanceController.isDarkMode() {
            AppearanceController.setDarkMode(shouldBeDark)
        }
    }

    private func minutes(_ components: DateComponents) -> Int? {
        guard let hour = components.hour, let minute = components.minute else { return nil }
        return hour * 60 + minute
    }
}
