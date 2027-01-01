import SwiftUI

/// One habit in this week: its icon and name, and seven dots.
struct WeekLine: View {
    static let step: CGFloat = 25

    let item: ProgressItem
    let today: Day

    var body: some View {
        let start = today.startOfWeek
        let week = StreakMath.tally(item.record, from: start, to: start + 6, today: today)
        HStack(spacing: Theme.Spacing.xs) {
            StampIcon(icon: item.habit.icon, ink: item.habit.color, size: 28)
            Text(item.habit.name)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { index in
                    LevelDot(level: item.record.level(start + index), ink: item.habit.color.ink, size: 20, isFuture: start + index > today)
                        .frame(width: Self.step)
                }
            }
        }
        .frame(minHeight: 34)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.habit.name)
        .accessibilityValue(week.due == 0 ? "No days yet" : "\(week.done) of \(week.due) days done")
    }
}
