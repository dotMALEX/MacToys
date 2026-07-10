import IOKit.pwr_mgt
import SwiftUI

/// Keeps the Mac awake via an IOKit power-management assertion — the same
/// public mechanism the `caffeinate` CLI and apps like Amphetamine use.
/// Unlike Always On Top, this needed no undocumented APIs at all.
final class AwakeModule: BaseModule, ObservableObject {
    @Published var keepDisplayOn: Bool {
        didSet {
            UserDefaults.standard.set(keepDisplayOn, forKey: "awake.keepDisplayOn")
            if hasAssertion { createAssertion() }
        }
    }
    @Published private(set) var expiresAt: Date?

    private var assertionID: IOPMAssertionID = 0
    private var hasAssertion = false
    private var expiryTimer: Timer?

    init() {
        keepDisplayOn = UserDefaults.standard.bool(forKey: "awake.keepDisplayOn")
        super.init(id: "awake", name: "Awake",
                    summary: "Keep the Mac awake without touching Energy Saver settings.",
                    iconSystemName: "cup.and.saucer")
    }

    override func start() {
        createAssertion()
    }

    override func stop() {
        expiryTimer?.invalidate()
        expiryTimer = nil
        expiresAt = nil
        releaseAssertion()
    }

    override func makeSettingsView() -> AnyView {
        AnyView(AwakeSettingsView(module: self))
    }

    func startIndefinitely() {
        expiryTimer?.invalidate()
        expiryTimer = nil
        expiresAt = nil
        isEnabled = true
    }

    func startTimed(minutes: Int) {
        isEnabled = true
        let interval = TimeInterval(minutes * 60)
        expiresAt = Date().addingTimeInterval(interval)

        expiryTimer?.invalidate()
        let timer = Timer(timeInterval: interval, repeats: false) { [weak self] _ in
            self?.isEnabled = false
        }
        RunLoop.main.add(timer, forMode: .common)
        expiryTimer = timer
    }

    func stopNow() {
        isEnabled = false
    }

    private func createAssertion() {
        releaseAssertion()
        let type = keepDisplayOn ? kIOPMAssertionTypeNoDisplaySleep : kIOPMAssertionTypeNoIdleSleep
        var id: IOPMAssertionID = 0
        let result = IOPMAssertionCreateWithName(
            type as CFString,
            IOPMAssertionLevel(kIOPMAssertionLevelOn),
            "MacToys is keeping this Mac awake" as CFString,
            &id
        )
        if result == kIOReturnSuccess {
            assertionID = id
            hasAssertion = true
        }
    }

    private func releaseAssertion() {
        guard hasAssertion else { return }
        IOPMAssertionRelease(assertionID)
        hasAssertion = false
    }
}
