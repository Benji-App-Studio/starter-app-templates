import SwiftUI

/// Seven day dots with weekday initials: filled on days with a workout, ringed for today.
struct ProfileDayStrip: View {
    let days: [(day: Date, trained: Bool)]
    let tint: Color

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(days, id: \.day) { item in
                let isToday = DateMath.calendar.isDateInToday(item.day)
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(item.day.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                    Circle()
                        .fill(item.trained ? tint : Theme.raised)
                        .frame(width: Theme.Size.profileDayDot, height: Theme.Size.profileDayDot)
                        .overlay {
                            Circle().strokeBorder(isToday ? Theme.ink : .clear, lineWidth: Theme.Size.selectBorder)
                        }
                        .overlay {
                            if item.trained {
                                Image(systemName: "checkmark")
                                    .font(Theme.Icon.check)
                                    .foregroundStyle(Theme.onAccent)
                            }
                        }
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(item.day.formatted(.dateTime.weekday(.wide))), \(item.trained ? "trained" : "rest")")
            }
        }
    }
}
