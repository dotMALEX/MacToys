import SwiftUI

struct LightSwitchSettingsView: View {
    @ObservedObject var module: LightSwitchModule

    var body: some View {
        Form {
            Section("Schedule") {
                DatePicker("Switch to light at", selection: $module.lightTime, displayedComponents: .hourAndMinute)
                DatePicker("Switch to dark at", selection: $module.darkTime, displayedComponents: .hourAndMinute)
                Text("Checked every minute while this module is enabled. Uses System Events, which will ask for Automation permission the first time.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
    }
}
