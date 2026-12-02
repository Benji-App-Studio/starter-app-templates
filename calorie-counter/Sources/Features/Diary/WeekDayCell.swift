import SwiftUI

/// One day in the week strip: weekday initial, a 36 pt ring with the date inside, and a short accent
/// bar under today.
struct WeekDayCell: View {
    let day: Int
    let calories: Int
    let target: Int
    let isToday: Bool
    let isFuture: Bool
    let action: () -> Void

    private var date: Date { DayKey.date(for: day) }

    var body: some View {
        Button {
            // Only past days open; today is already on screen and later days are disabled.
            guard opensDetail else { return }
            action()
        } label: {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(date, format: .dateTime.weekday(.narrow))
                    .font(Theme.Typeface.caption.weight(isToday ? .heavy : .regular))
                    .foregroundStyle(isToday ? Theme.accentInk : Theme.secondary)
                ZStack {
                    RingArc(
                        diameter: Theme.Size.weekRing - Theme.Size.weekRingStroke,
                        lineWidth: Theme.Size.weekRingStroke,
                        progress: target > 0 ? Double(calories) / Double(target) : 0,
                        color: calories > target ? Theme.over : Theme.accent,
                        track: Theme.track
                    )
                    Text(DayKey.dayOfMonth(day), format: .number)
                        .font(Theme.Typeface.caption.weight(.heavy))
                        .monospacedDigit()
                        .foregroundStyle(isToday ? Theme.accentInk : Theme.ink)
                }
                .frame(width: Theme.Size.weekRing, height: Theme.Size.weekRing)
                Rectangle()
                    .fill(isToday ? Theme.accent : .clear)
                    .frame(width: Theme.Size.weekRing / 2, height: Theme.Size.todayBar)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            .opacity(isFuture ? Theme.Opacity.future : 1)
        }
        .buttonStyle(RowPressStyle())
        .disabled(isFuture)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel(isToday ? "Today, \(dayName)" : dayName)
        .accessibilityValue(spokenValue)
        .accessibilityHint(opensDetail ? "Opens this day" : "")
        .accessibilityAddTraits(isToday ? .isSelected : [])
    }

    private var opensDetail: Bool { !isToday && !isFuture }

    private var dayName: String { date.formatted(.dateTime.weekday(.wide).day()) }

    /// "1,450 of 1,900 calories, 450 left", "120 over", or "nothing logged".
    private var spokenValue: String {
        if isFuture { return "" }
        if calories == 0 { return "Nothing logged" }
        let left = target - calories
        let rest = left >= 0 ? "\(left.formatted()) left" : "\(abs(left).formatted()) over"
        return "\(calories.formatted()) of \(target.formatted()) calories, \(rest)"
    }
}
