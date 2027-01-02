import SwiftData
import SwiftUI

/// One reminder: the time, the days and the breath. Nothing changes before Save.
struct ReminderSheet: View {
    /// Nil makes a new one.
    let reminder: Reminder?

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var time: Date
    @State private var days: Set<Int>
    @State private var exerciseID: String?
    @State private var isSaved = false

    init(reminder: Reminder?) {
        self.reminder = reminder
        _time = State(initialValue: reminder?.time ?? Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: .now) ?? .now)
        _days = State(initialValue: Set(reminder?.weekdays ?? Array(1...7)))
        _exerciseID = State(initialValue: reminder?.exerciseID)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack {
                    Text(reminder == nil ? "New reminder" : "Reminder").font(Theme.Typeface.title).accessibilityAddTraits(.isHeader)
                    Spacer()
                    SheetCloseButton { dismiss() }
                }
                DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    .font(Theme.Typeface.headline)
                    .card()
                CardGroup(title: "Days") { weekdays }
                CardGroup(title: "Breath") {
                    HStack {
                        Text("It suggests")
                        Spacer(minLength: Theme.Spacing.xs)
                        Picker("It suggests", selection: $exerciseID) {
                            Text("Your daily breath").tag(String?.none)
                            ForEach(Catalog.exercises) { Text($0.name).tag(String?.some($0.id)) }
                        }
                        .labelsHidden()
                    }
                    .frame(minHeight: Theme.Size.tap)
                }
                if let reminder {
                    SettingsRow(title: "Delete this reminder", symbol: "trash", color: Theme.danger) {
                        context.delete(reminder)
                        dismiss()
                    }
                    .card(padding: Theme.Spacing.xs)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Save", action: save)
                .disabled(days.isEmpty)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.page)
        }
        .foregroundStyle(Theme.ink)
        .tint(Theme.accent)
        .presentationBackground(Theme.page)
        .dynamicTypeSize(...Theme.pageTypeLimit)
    }

    private var weekdays: some View {
        let first = Calendar.current.firstWeekday
        let order = (0..<7).map { (first - 1 + $0) % 7 + 1 }
        return HStack(spacing: 5) {
            ForEach(order, id: \.self) { day in
                let isOn = days.contains(day)
                Button { if isOn { days.remove(day) } else { days.insert(day) } } label: {
                    Text(Calendar.current.veryShortStandaloneWeekdaySymbols[day - 1])
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(isOn ? Theme.page : Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                        .background(isOn ? Theme.ink : Theme.sunk, in: .rect(cornerRadius: Theme.Radius.chip))
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle(scale: 0.94))
                .accessibilityLabel(Calendar.current.weekdaySymbols[day - 1])
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .animation(Motion.quick, value: days)
        .sensoryFeedback(.selection, trigger: days)
    }

    private func save() {
        guard !isSaved else { return }
        isSaved = true
        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
        let hour = parts.hour ?? 12, minute = parts.minute ?? 0
        if let reminder {
            reminder.hour = hour
            reminder.minute = minute
            reminder.weekdays = days.sorted()
            reminder.exerciseID = exerciseID
            reminder.isOn = true
        } else {
            context.insert(Reminder(hour: hour, minute: minute, weekdays: days.sorted(), exerciseID: exerciseID))
        }
        dismiss()
    }
}
