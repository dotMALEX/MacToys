import SwiftUI

struct AwakeSettingsView: View {
    @ObservedObject var module: AwakeModule
    @State private var customMinutes: Int = 30

    var body: some View {
        Form {
            Section("Status") {
                HStack {
                    Image(systemName: module.isEnabled ? "cup.and.saucer.fill" : "cup.and.saucer")
                        .foregroundStyle(module.isEnabled ? .green : .secondary)
                    if module.isEnabled {
                        if let expiresAt = module.expiresAt {
                            Text("Awake until \(expiresAt.formatted(date: .omitted, time: .shortened))")
                        } else {
                            Text("Awake indefinitely")
                        }
                    } else {
                        Text("Not keeping the Mac awake")
                    }
                    Spacer()
                    if module.isEnabled {
                        Button("Stop") { module.stopNow() }
                    }
                }
            }

            Section("Keep awake") {
                Toggle("Keep the display on too (not just the system)", isOn: $module.keepDisplayOn)

                Button("Keep awake indefinitely") { module.startIndefinitely() }

                HStack {
                    Stepper(value: $customMinutes, in: 5...480, step: 5) {
                        Text("For \(customMinutes) minutes")
                    }
                    Button("Start") { module.startTimed(minutes: customMinutes) }
                }
            }
        }
        .formStyle(.grouped)
    }
}
