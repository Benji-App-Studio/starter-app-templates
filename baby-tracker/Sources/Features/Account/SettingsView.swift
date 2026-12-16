import SwiftUI

/// Appearance, volume unit, reminders and whether notifications can reach this iPhone.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    @State private var notificationsOn: Bool?

    var body: some View {
        @Bindable var model = model
        AccountPage(title: "Settings") {
            FormGroup {
                AccountMenuRow(title: "Appearance", options: Appearance.allCases, label: \.title, selection: $model.appearance)
                AccountMenuRow(title: "Volume", options: VolumeUnit.allCases, label: \.title, selection: $model.volumeUnit)
                NavigationLink { RemindersView() } label: { AccountRowLabel(title: "Reminders") }
                    .buttonStyle(.plain)
            }
            .padding(.top, Theme.Spacing.lg)

            AccountSectionTitle(text: "Notifications")
            FormGroup {
                AccountRowLabel(title: "Notifications",
                                subtitle: notificationsOn == false ? "Reminders can't reach you while these are off." : "Reminders for feeds, naps and pumping.",
                                value: notificationsOn == true ? "On" : "Off",
                                chevron: false)
                    .accessibilityElement(children: .combine)
                if notificationsOn == false {
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    } label: {
                        AccountActionLabel(title: "Turn on in Settings")
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .task(id: scenePhase) { notificationsOn = await Notifications.status() == .authorized }
    }
}
