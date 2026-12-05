import SwiftUI

/// One day in the week strip: weekday, date in a circle (filled when selected), and up to four
/// dots in the colors of that day's tasks.
struct DayCell: View {
    let date: Date
    let isSelected: Bool
    let dots: [TaskColor]
    var count = 0
    var showsWeekday = true
    let action: () -> Void

    var body: some View {
        let isToday = PlanDay.start(date) == PlanDay.today
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                if showsWeekday {
                    Text(date.formatted(.dateTime.weekday(.abbreviated)))
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(Theme.muted)
                }
                Text(date.formatted(.dateTime.day()))
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(isSelected ? AnyShapeStyle(Theme.onAccent)
                                     : isToday ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.ink))
                    .frame(width: 36, height: 36)
                    .background {
                        Circle()
                            .fill(.tint)
                            .scaleEffect(isSelected ? 1 : 0.4)
                            .opacity(isSelected ? 1 : 0)
                    }
                HStack(spacing: 2) {
                    ForEach(Array(dots.enumerated()), id: \.offset) { _, color in
                        Circle().fill(color.color).frame(width: 5, height: 5)
                    }
                }
                .frame(height: 5)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
            .contentShape(.rect)
            .animation(Motion.quick, value: isSelected)
        }
        .buttonStyle(PressStyle(scale: 0.94))
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityLabel(date.formatted(date: .complete, time: .omitted))
        .accessibilityValue(count == 0 ? "No tasks" : count == 1 ? "1 task" : "\(count) tasks")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
