import SwiftUI

/// A list of hours. With the reminder on, picking one saves it, reschedules and closes. With it off,
/// the hour is saved and the sheet turns into the pre-prompt in place, so turning the reminder on
/// (and any system permission prompt) is always the person's own choice.
struct ReminderTimeSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(ReminderStore.self) private var reminders
    @Environment(\.dismiss) private var dismiss
    @State private var permission: ReminderPermissionMode?
    @State private var pickedHour: Int?
    @State private var failed = false

    var body: some View {
        let current = reminders.hour(answer: model.answer("checkInTime"))
        NavigationStack {
            Group {
                if let permission {
                    ReminderPermissionView(hour: pickedHour ?? current, mode: permission) { _ in dismiss() }
                        .transition(.opacity)
                } else {
                    HourList(current: current, isWorking: pickedHour != nil, onChoose: choose)
                        .safeAreaInset(edge: .top) {
                            note
                        }
                        .transition(.opacity)
                }
            }
            .animation(Motion.step, value: permission)
            .navigationTitle("Reminder time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.paper)
    }

    private var note: some View {
        Group {
            if failed {
                Label("iOS did not take the new time. Pick it again in a moment.", systemImage: "exclamationmark.circle")
                    .foregroundStyle(Theme.ink)
            } else {
                Text(reminders.isEnabled
                     ? "One notification a day, at the hour you pick."
                     : "The reminder is off. Pick an hour, then choose whether to turn it on.")
                    .foregroundStyle(Theme.secondary)
            }
        }
        .font(Theme.Typeface.caption)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.xs)
    }

    private func choose(_ hour: Int) {
        pickedHour = hour
        failed = false
        Task {
            // A reminder that is on but blocked in iOS Settings cannot be rescheduled: say why first.
            if reminders.isEnabled {
                await reminders.refreshAccess()
                if reminders.access == .denied {
                    permission = .denied
                    return
                }
            }
            guard await reminders.setHour(hour) else {
                failed = true
                pickedHour = nil
                return
            }
            guard !reminders.isEnabled else {
                dismiss()
                return
            }
            await reminders.refreshAccess()
            permission = ReminderPermissionMode(access: reminders.access)
        }
    }
}
