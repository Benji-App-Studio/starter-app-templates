import SwiftUI

/// A reminder as it will look, with the real time of the next one.
struct ReminderPreview: View {
    let schedule: ReminderSchedule

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image("AppMark")
                .resizable()
                .frame(width: 42, height: 42)
                .clipShape(.rect(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(ReminderConfig.title).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                    Spacer()
                    Text(next).font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
                }
                Text(ReminderConfig.bodies[0]).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }

    private var next: String {
        let slot = Reminders.slots(schedule, lastDrink: .now, isFullToday: false, now: .now).first
        return (slot?.date ?? .now).formatted(date: .omitted, time: .shortened)
    }
}
