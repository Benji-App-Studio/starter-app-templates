import SwiftUI

/// Seven day circles under their weekday letters. The selected day is filled; days with any
/// activity carry a dot.
struct WeekStrip: View {
    let selected: Date
    let activeDays: Set<Date>
    var tint: Color = Theme.accent
    let select: (Date) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(DayMath.week(containing: selected), id: \.self) { day in
                let isSelected = DayMath.isSameDay(day, selected)
                let isToday = DayMath.isSameDay(day, .now)
                Button { select(day) } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(day.formatted(.dateTime.weekday(.narrow)))
                            .font(Theme.Typeface.tiny)
                            .foregroundStyle(Theme.secondary)
                        Text(day.formatted(.dateTime.day()))
                            .font(Theme.Typeface.label)
                            .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                            .frame(width: Theme.Size.dayCircle, height: Theme.Size.dayCircle)
                            .background(isSelected ? tint : Theme.fill, in: .circle)
                            .overlay(Circle().stroke(isToday && !isSelected ? tint : .clear, lineWidth: 2))
                        Circle()
                            .fill(activeDays.contains(DayMath.start(day)) ? tint : .clear)
                            .frame(width: 5, height: 5)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).month().day()))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityValue(activeDays.contains(DayMath.start(day)) ? "Active" : "")
            }
        }
        .animation(Motion.quick, value: selected)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
