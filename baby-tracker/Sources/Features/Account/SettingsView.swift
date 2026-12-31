import SwiftUI
import UserNotifications

/// Look, units, reminders and whether notifications can reach this iPhone.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var permission: UNAuthorizationStatus?

    private var permissionText: (value: String, line: String) {
        switch permission {
        case .denied: ("Off", "Reminders can't reach you while these are off.")
        case .notDetermined: ("Not set up", "You are asked when you save your first reminder.")
        case nil: ("", "Reminders for feeds, naps and pumping.")
        default: ("On", "Reminders for feeds, naps and pumping.")
        }
    }

    var body: some View {
        @Bindable var model = model
        AccountPage(title: "Settings") {
            FormGroup {
                AccountMenuRow(title: "Appearance", options: Appearance.allCases, label: \.title, selection: $model.appearance)
            }
            .padding(.top, Theme.Spacing.md)

            AccountSectionTitle(text: "Units")
            FormGroup {
                AccountMenuRow(title: "Volume", options: VolumeUnit.allCases, label: \.title, selection: $model.units.volume)
                AccountMenuRow(title: "Weight and length", options: BodyUnit.allCases, label: \.title, selection: $model.units.body)
                AccountMenuRow(title: "Temperature", options: TemperatureUnit.allCases, label: \.title, selection: $model.units.temperature)
            }

            AccountSectionTitle(text: "Notifications")
            FormGroup {
                Button { navigator.path.append(.reminders) } label: { AccountRowLabel(title: "Reminders") }
                    .buttonStyle(PressStyle())
                AccountRowLabel(title: "Notifications", subtitle: permissionText.line, value: permissionText.value, chevron: false)
                    .accessibilityElement(children: .combine)
                if permission == .denied {
                    Button {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                    } label: {
                        AccountActionLabel(title: "Turn on in Settings")
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
        .task(id: scenePhase) { permission = await Notifications.status() }
    }
}
