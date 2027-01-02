import SwiftUI

/// The two reminders, and when the kitchen usually closes.
struct RemindersView: View {
    @Environment(FastingPreferences.self) private var preferences
    @Environment(\.scenePhase) private var scenePhase
    @State private var access = NotificationAccess.notAsked

    var body: some View {
        @Bindable var preferences = preferences
        SheetPage(title: "Reminders", note: "These two and nothing else.") {
            RowCard { ReminderSwitches(access: $access) }
            if access == .denied, preferences.startReminder || preferences.endAlert { DeniedCard() }
            RowCard {
                DatePicker("Usual last bite", selection: $preferences.startTime, displayedComponents: .hourAndMinute).frame(minHeight: Theme.Size.row)
            }
        }
        .font(Theme.Typeface.strong)
        .foregroundStyle(Theme.ink)
        .tint(Theme.accent)
        .presentationDetents([.medium, .large])
        .task(id: scenePhase) { access = await Reminders.access() }
    }
}

/// Used here and at the first start. The question of iOS comes after the first switch.
struct ReminderSwitches: View {
    @Binding var access: NotificationAccess
    @Environment(FastingPreferences.self) private var preferences
    @Environment(\.openURL) private var openURL
    @State private var isDenied = false

    var body: some View {
        @Bindable var preferences = preferences
        VStack(spacing: 0) {
            toggle("When it is time to light it", "At \(FastFormat.time(preferences.startTime)), if no candle burns", $preferences.startReminder)
            RowLine()
            toggle("When the candle burned down", "Once, at the end of your fast", $preferences.endAlert)
        }
        .tint(Theme.accent)
        .task {
            // After a move to a new phone the settings come back, but iOS was never asked here. So they show as off.
            guard await Reminders.access() == .notAsked else { return }
            preferences.startReminder = false
            preferences.endAlert = false
        }
        .onChange(of: preferences.startReminder) { _, isOn in if isOn { ask { preferences.startReminder = false } } }
        .onChange(of: preferences.endAlert) { _, isOn in if isOn { ask { preferences.endAlert = false } } }
        .alert(ReminderConfig.deniedTitle, isPresented: $isDenied) {
            Button("Open Settings") { if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) } }
            Button("Not now", role: .cancel) {}
        } message: { Text(ReminderConfig.deniedMessage) }
    }

    private func toggle(_ title: String, _ note: String, _ isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                Text(note).font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.row)
    }

    private func ask(_ turnOff: @escaping () -> Void) {
        Task {
            switch await Reminders.access() {
            case .allowed: break
            case .notAsked: if !(await Reminders.requestPermission()) { turnOff() }
            case .denied:
                turnOff()
                isDenied = true
            }
            access = await Reminders.access()
        }
    }
}

struct DeniedCard: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        Button { if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) } } label: {
            Card(padding: Theme.Spacing.md) {
                SettingRow(symbol: "bell.slash.fill", title: ReminderConfig.deniedTitle, note: "Tap to allow them in the Settings app.", color: Theme.danger, opens: "arrow.up.right")
            }
        }
        .buttonStyle(SinkStyle())
    }
}
