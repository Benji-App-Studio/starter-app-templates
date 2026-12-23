import SwiftUI

/// Seven days under three-letter weekday labels. Each day is a ring that fills as the day's tasks
/// get done (or full on an active day); the selected day sits in a soft tinted capsule and today
/// carries a dot above its label.
struct WeekStrip: View {
    let selected: Date
    let activeDays: Set<Date>
    var tint: Color = Theme.accent
    /// How much of a day is done, 0...1. Nil falls back to `activeDays` (full ring or empty).
    var progress: ((Date) -> Double)?
    let select: (Date) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(DayMath.week(containing: selected), id: \.self) { day in
                cell(day)
            }
        }
        .animation(Motion.quick, value: selected)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func cell(_ day: Date) -> some View {
        let isSelected = DayMath.isSameDay(day, selected)
        let isToday = DayMath.isSameDay(day, .now)
        let isPast = DayMath.start(day) < DayMath.start(.now)
        let filled = progress?(day) ?? (activeDays.contains(DayMath.start(day)) ? 1 : 0)
        return Button { select(day) } label: {
            VStack(spacing: Theme.Spacing.xxs + 2) {
                Circle()
                    .fill(isToday ? tint : .clear)
                    .frame(width: Theme.Size.todayDot, height: Theme.Size.todayDot)
                Text(day.formatted(.dateTime.weekday(.abbreviated)))
                    .font(Theme.Typeface.tiny.weight(.medium))
                    .foregroundStyle(isSelected ? tint : isPast ? Theme.secondary.opacity(0.7) : Theme.secondary)
                ZStack {
                    Circle().stroke(Theme.hairline, lineWidth: Theme.Size.ringStroke)
                    Circle()
                        .trim(from: 0, to: filled)
                        .stroke(tint, style: StrokeStyle(lineWidth: Theme.Size.ringStroke, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text(day.formatted(.dateTime.day(.twoDigits)))
                        .font(.system(.callout, weight: .semibold))
                        .foregroundStyle(isSelected ? tint : isPast ? Theme.secondary.opacity(0.7) : Theme.ink)
                        .monospacedDigit()
                }
                .frame(width: Theme.Size.dayCircle, height: Theme.Size.dayCircle)
            }
            .padding(.vertical, Theme.Spacing.xxs + 2)
            .frame(width: Theme.Size.dayCircle + Theme.Spacing.xs)
            .background(isSelected ? tint.opacity(0.12) : .clear, in: .capsule)
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: filled)
        .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month().day()))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityValue(filled >= 1 ? "Done" : filled > 0 ? "\(Int(filled * 100)) percent done" : "")
    }
}
