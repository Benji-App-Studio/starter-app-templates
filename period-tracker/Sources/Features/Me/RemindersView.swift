import SwiftUI

/// The reminders, when they come and what they say.
struct RemindersView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @State private var access = NotificationAccess.notAsked

    var body: some View {
        @Bindable var model = model
        SheetPage(title: "Reminders", note: "These and nothing else.") {
            RowCard { ReminderSwitches(access: $access) }
            if access == .denied { DeniedCard() }
            RowCard {
                FormRow(title: "They come at") {
                    Picker("They come at", selection: $model.reminderHour) { ForEach(6..<24, id: \.self) { Text(Self.hour($0)).tag($0) } }.rowMenu()
                }
                RowLine()
                StepRow(title: "Before the period", value: model.periodLeadDays, limits: 0...7, text: { $0 == 0 ? "same day" : $0.days }) { model.periodLeadDays = $0 }
            }
            QuietCard()
        }
        .font(Theme.Typeface.strong)
        .foregroundStyle(Theme.ink)
        .tint(Theme.accentInk)
        .task(id: scenePhase) { access = await Reminders.access() }
    }

    static func hour(_ hour: Int) -> String {
        Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 1, hour: hour))?.formatted(date: .omitted, time: .shortened) ?? "\(hour):00"
    }
}

/// What stands on the lock screen, as it will look there.
struct QuietCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let words = ReminderConfig.period(days: model.periodLeadDays, isQuiet: model.quietReminders)
        RowCard {
            Toggle(isOn: $model.quietReminders) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Quiet words").font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                    Text("Nobody who sees your phone knows what it is about.").font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
                }
            }
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.row)
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "camera.macro").foregroundStyle(Theme.onAccent).frame(width: 36, height: 36).background(Theme.accent, in: .rect(cornerRadius: 9))
                VStack(alignment: .leading, spacing: 1) {
                    Text(words.title).font(Theme.Typeface.note.weight(.semibold)).foregroundStyle(Theme.ink)
                    Text(words.body).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Theme.Spacing.sm)
            .background(Theme.well, in: .rect(cornerRadius: 20))
            .padding(.bottom, Theme.Spacing.sm)
            .animation(Motion.quick, value: words.title)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("On the lock screen: \(words.title). \(words.body)")
        }
        .tint(Theme.accentInk)
    }
}

/// Used here and on the first start. The question of iOS comes after the first switch.
struct ReminderSwitches: View {
    @Binding var access: NotificationAccess
    @Environment(AppModel.self) private var model
    @Environment(DayClock.self) private var clock
    @Environment(\.openURL) private var openURL
    @State private var isDenied = false

    var body: some View {
        @Bindable var model = model
        VStack(spacing: 0) {
            if model.goal != .pregnancy {
                toggle("Before my period", model.periodLeadDays == 0 ? "On the likely day" : "\(model.periodLeadDays.days) before the likely day", $model.periodReminder)
                RowLine()
            }
            if model.canShowFertile(clock.today), model.showsFertility {
                toggle("When my fertile days likely start", "Once in each cycle", $model.fertileReminder)
                RowLine()
            }
            toggle("To write my day", "Only when nothing is written yet", $model.dailyLogReminder)
        }
        .tint(Theme.accentInk)
        .task {
            // After a move to a new phone the settings come back, but iOS was never asked here. So they show as off.
            guard await Reminders.access() == .notAsked else { return }
            model.periodReminder = false
            model.fertileReminder = false
            model.dailyLogReminder = false
        }
        .onChange(of: model.periodReminder) { _, isOn in if isOn { ask { model.periodReminder = false } } }
        .onChange(of: model.fertileReminder) { _, isOn in if isOn { ask { model.fertileReminder = false } } }
        .onChange(of: model.dailyLogReminder) { _, isOn in if isOn { ask { model.dailyLogReminder = false } } }
        .alert(ReminderConfig.deniedTitle, isPresented: $isDenied) {
            Button("Open Settings") { openSettings() }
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

    private func openSettings() { if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) } }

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
            RowCard { SettingRow(symbol: "bell.slash.fill", title: ReminderConfig.deniedTitle, note: "Tap to allow them in the Settings app.", color: Theme.danger, opens: "arrow.up.right") }
        }
        .buttonStyle(SinkStyle())
    }
}
