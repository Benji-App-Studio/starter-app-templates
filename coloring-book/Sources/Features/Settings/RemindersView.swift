import SwiftUI

/// A daily nudge to color, as a local notification: on or off, a time, and which days.
struct RemindersView: View {
    @Environment(AppModel.self) private var model
    @State private var time = Date.now
    @State private var notice: Notice?

    private let symbols = Calendar.current.veryShortStandaloneWeekdaySymbols
    private let names = Calendar.current.weekdaySymbols

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Toggle("Get reminders", isOn: $model.remindersOn)
                    .tint(Theme.accent)
            } footer: {
                Text("A notification from this device at the time you pick. Nothing is sent anywhere.")
            }

            if model.remindersOn {
                Section("Time") {
                    DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .frame(maxWidth: .infinity)
                }
                Section("Repeat") {
                    HStack(spacing: 0) {
                        ForEach(1...7, id: \.self) { weekday in
                            let isOn = model.reminderDays.contains(weekday)
                            Button {
                                toggle(weekday)
                            } label: {
                                Text(symbols[weekday - 1])
                                    .font(Theme.Typeface.callout.weight(.semibold))
                                    .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                                    .frame(width: 36, height: 36)
                                    .background(isOn ? Theme.accent : Theme.well, in: .circle)
                                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                                    .contentShape(.rect)
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel(names[weekday - 1])
                            .accessibilityAddTraits(isOn ? .isSelected : [])
                        }
                    }
                    .animation(Motion.quick, value: model.reminderDays)
                }
            }
        }
        .navigationTitle("Reminders to color")
        .navigationBarTitleDisplayMode(.inline)
        .animation(Motion.step, value: model.remindersOn)
        .sensoryFeedback(.impact(weight: .light), trigger: model.remindersOn)
        .sensoryFeedback(.selection, trigger: model.reminderDays)
        .noticeAlert($notice)
        .onAppear {
            time = Calendar.current.date(bySettingHour: model.reminderMinutes / 60, minute: model.reminderMinutes % 60, second: 0, of: .now) ?? .now
        }
        .onChange(of: time) { _, new in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: new)
            model.reminderMinutes = (parts.hour ?? 19) * 60 + (parts.minute ?? 0)
        }
        .task(id: Schedule(on: model.remindersOn, minutes: model.reminderMinutes, days: model.reminderDays)) {
            await apply()
        }
    }

    private struct Schedule: Equatable {
        let on: Bool
        let minutes: Int
        let days: Set<Int>
    }

    private func toggle(_ weekday: Int) {
        if model.reminderDays.contains(weekday) {
            // Keep at least one day, or the reminder would never come.
            if model.reminderDays.count > 1 { model.reminderDays.remove(weekday) }
        } else {
            model.reminderDays.insert(weekday)
        }
    }

    private func apply() async {
        guard model.remindersOn else {
            ReminderScheduler.cancelColoring()
            return
        }
        let scheduled = await ReminderScheduler.scheduleColoring(minutes: model.reminderMinutes, weekdays: model.reminderDays)
        if !scheduled {
            model.remindersOn = false
            notice = Notice(title: "Notifications are off", message: "Turn them on for \(AppConfig.name) in Settings to get reminders.")
        }
    }
}
