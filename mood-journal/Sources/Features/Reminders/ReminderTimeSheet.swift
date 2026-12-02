import SwiftUI

/// A list of hours. Picking one saves it, reschedules the reminder when it is on, and closes.
struct ReminderTimeSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(ReminderStore.self) private var reminders
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let current = reminders.hour(answer: model.answer("checkInTime"))
        NavigationStack {
            List(JournalConfig.reminderHourChoices, id: \.self) { hour in
                Button {
                    choose(hour)
                } label: {
                    HStack {
                        Text(DayKey.hour(hour))
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .monospacedDigit()
                        Spacer()
                        if hour == current {
                            Image(systemName: "checkmark")
                                .font(Theme.Typeface.label)
                                .foregroundStyle(Theme.accent)
                                .accessibilityHidden(true)
                        }
                    }
                    .contentShape(.rect)
                }
                .accessibilityAddTraits(hour == current ? .isSelected : [])
                .listRowBackground(Theme.lifted)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.paper)
            .navigationTitle("Reminder time")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .top) {
                Text("One notification a day, at the hour you pick.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.xs)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func choose(_ hour: Int) {
        Task {
            await reminders.setHour(hour)
            dismiss()
        }
    }
}
