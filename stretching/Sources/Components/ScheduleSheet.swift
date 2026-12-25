import SwiftData
import SwiftUI

/// A short sheet to pick a day and time for a class, with an optional reminder. Done adds it to
/// Scheduled classes on Home.
struct ScheduleSheet: View {
    let item: StretchClass
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var date = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now
    @State private var remind = true
    @State private var picking: Picking?
    @State private var detent = PresentationDetent.medium

    enum Picking { case day, time }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                SheetHeader(title: "Schedule your class") { dismiss() }
                Text(item.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)

                FieldButton(label: "Day", value: date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()),
                            symbol: "calendar", isActive: picking == .day) { toggle(.day) }
                if picking == .day {
                    DatePicker("Day", selection: $date, in: Date.now..., displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                }
                FieldButton(label: "Time", value: date.formatted(date: .omitted, time: .shortened),
                            symbol: "clock", isActive: picking == .time) { toggle(.time) }
                if picking == .time {
                    DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .frame(maxWidth: .infinity)
                }
                Toggle("Reminder", isOn: $remind)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .frame(minHeight: Theme.Size.tapTarget)
                Text(remind ? "\(AppConfig.name) will send a notification at this time." : "It will show under Scheduled classes on Home.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .animation(Motion.step, value: picking)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Done") { save() }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xs)
                .background(Theme.background)
        }
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.medium, .large], selection: $detent)
        .presentationDragIndicator(.visible)
    }

    private func toggle(_ field: Picking) {
        picking = picking == field ? nil : field
        if picking != nil { detent = .large }
    }

    private func save() {
        let scheduled = ScheduledClass(classID: item.id, date: date, remind: remind)
        context.insert(scheduled)
        try? context.save()
        let id = scheduled.id
        let title = item.title
        let when = date
        if remind {
            Task {
                if await Reminders.requestPermission() == .granted {
                    await Reminders.schedule(classID: item.id, id: id, title: title, at: when)
                }
            }
        }
        model.showToast("\(title) is scheduled for \(dayText(when))")
        dismiss()
    }

    /// "today at 7:00 PM", "tomorrow at 8:30 AM" or "Friday, Dec 19 at 7:00 PM".
    private func dayText(_ date: Date) -> String {
        let calendar = Calendar.current
        let time = date.formatted(date: .omitted, time: .shortened)
        if calendar.isDateInToday(date) { return "today at \(time)" }
        if calendar.isDateInTomorrow(date) { return "tomorrow at \(time)" }
        return "\(date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day())) at \(time)"
    }
}
