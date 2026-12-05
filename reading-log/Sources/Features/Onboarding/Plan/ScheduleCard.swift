import SwiftUI

/// The reading days and time picked two steps earlier, shown back as part of the plan.
struct ScheduleCard: View {
    let slot: ReminderSlot

    private let letters = Calendar.current.veryShortWeekdaySymbols

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline) {
                Text("Your reading days")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Text(slot.timeText)
                    .font(Theme.Typeface.stat)
                    .foregroundStyle(Theme.accent)
            }
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(1...7, id: \.self) { day in
                    let isOn = slot.weekdays.contains(day)
                    Circle()
                        .fill(isOn ? Theme.accent : Theme.well)
                        .aspectRatio(1, contentMode: .fit)
                        .frame(maxWidth: Theme.Size.dayDot)
                        .overlay {
                            Text(letters[day - 1])
                                .font(Theme.Typeface.label)
                                .foregroundStyle(isOn ? Theme.onAccent : Theme.muted)
                        }
                        .frame(maxWidth: .infinity)
                }
            }
            .dynamicTypeSize(...Theme.illustrationTypeLimit)
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Reading on \(slot.daysText) at \(slot.timeText)")
    }
}
