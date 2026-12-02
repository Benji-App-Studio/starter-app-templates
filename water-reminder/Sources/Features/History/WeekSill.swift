import SwiftUI

/// The last seven days as seven glasses on a windowsill, oldest on the left and today on the
/// right, each filled to its share of that day's goal, with the weekday under the sill. With
/// nothing logged the glasses still stand there, empty, so the week keeps its shape. VoiceOver hears
/// the sill as one element with each day's amount.
struct WeekSill: View {
    let week: [DaySummary]
    let today: String
    let unit: VolumeUnit

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var spoken: String {
        week.map { day in
            let name = DayKey.date(for: day.day).formatted(.dateTime.weekday(.wide))
            guard day.totalMl > 0 else { return "\(name), nothing logged" }
            let amount = Volume.spoken(day.totalMl, of: day.goalMl, in: unit)
            return day.reached ? "\(name), \(amount), goal reached" : "\(name), \(amount)"
        }
        .joined(separator: "; ")
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                ForEach(week) { day in
                    SillDay(summary: day)
                }
            }
            // Pouring from History fills today's glass the way it fills on Today.
            .animation(reduceMotion ? nil : Motion.pour, value: week.map(\.totalMl))
            Capsule()
                .fill(Theme.hairline)
                .frame(height: Theme.Stroke.sill)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(week) { day in
                    let isToday = day.day == today
                    Text(DayKey.date(for: day.day).formatted(.dateTime.weekday(.abbreviated)))
                        .font(Theme.Typeface.scale.weight(isToday ? .semibold : .medium))
                        .foregroundStyle(isToday ? Theme.accentInk : Theme.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Scale.line)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.top, Theme.Spacing.xs)
        }
        // Seven columns share the width; past this size the labels would not fit them.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This week's glasses")
        .accessibilityValue(spoken)
    }
}
