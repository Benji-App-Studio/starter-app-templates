import SwiftUI

/// "Daily reminder": the days and the time for one reminder slot.
struct ReminderSheet: View {
    let slot: ReminderSlot
    let onSave: (ReminderSlot) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var weekdays: Set<Int> = []
    @State private var time = Date.now
    @State private var saves = 0

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "Daily reminder", symbol: "bell.fill") { dismiss() }
            VStack(spacing: Theme.Spacing.lg) {
                Text("Set a daily reminder to help you reach your reading goals!")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                WeekdayPicker(weekdays: $weekdays)
                DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .frame(minHeight: Theme.Size.tapTarget)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: 0)
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Set Reminder", isEnabled: !weekdays.isEmpty) {
                    var saved = slot
                    saved.weekdays = weekdays
                    saved.time = time
                    saved.isOn = true
                    saves += 1
                    onSave(saved)
                    dismiss()
                }
                if !slot.weekdays.isEmpty {
                    LinkButton(title: "Clear reminder", ink: Theme.danger) {
                        onSave(ReminderSlot(id: slot.id))
                        dismiss()
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .background(Theme.surface.ignoresSafeArea())
        .presentationDetents([.fraction(0.62), .large])
        .presentationDragIndicator(.visible)
        .dynamicTypeSize(...Theme.typeLimit)
        .sensoryFeedback(.success, trigger: saves)
        .onAppear {
            weekdays = slot.weekdays
            time = slot.time
        }
    }
}
