import SwiftData
import SwiftUI

/// A switch or a choice that turns alerts on. iOS is asked when the first one is switched on, and when
/// alerts cannot come through, the way to change that stands under it.
struct AlertPermission<Content: View>: View {
    let isOn: Bool
    @ViewBuilder let content: Content
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.openURL) private var openURL
    @State private var permission = NotificationPermission.granted

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            content
            if isOn {
                if !model.alertsEnabled {
                    row("All alerts are off. Switch them on", "bell.slash") { model.alertsEnabled = true }
                } else if permission == .notAsked {
                    row("Allow alerts", "bell.badge") { Task { await ask() } }
                } else if permission != .granted {
                    row("Alerts are off for this app. Open iPhone Settings", "bell.slash") {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                    }
                }
            }
        }
        .task { permission = await Reminders.currentPermission() }
        .onChange(of: isOn) { _, on in if on, permission == .notAsked { Task { await ask() } } }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            Task { permission = await Reminders.currentPermission() }
        }
    }

    private func ask() async {
        permission = await Reminders.requestPermission()
        // Everything that waits for a reminder gets one now.
        if permission == .granted { TaskActions.save(context) }
    }

    private func row(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.target, alignment: .leading)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
