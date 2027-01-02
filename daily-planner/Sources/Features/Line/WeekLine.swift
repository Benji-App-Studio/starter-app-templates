import SwiftUI

/// The week as a small line: each day has its number and a few tiny cloths in the colors of its things.
struct WeekLine: View {
    let days: [Date]
    let selected: Date
    let today: Date
    let tasks: [PlannerTask]
    let onPick: (Date) -> Void
    /// -1 or 1: a week back or on.
    let onWeek: (Int) -> Void

    var body: some View {
        let index = DayIndex(tasks)
        HStack(spacing: 0) {
            ForEach(days, id: \.self) { day in
                dayButton(day, index.things(on: day)).switchesAtOnce()
            }
        }
        .background(alignment: .top) {
            Canvas { context, size in
                context.rope(RopeCurve(from: 4, to: size.width - 4, y: 54, sag: 4).path())
            }
            .accessibilityHidden(true)
        }
        .contentShape(.rect)
        .gesture(DragGesture(minimumDistance: 24).onEnded { drag in
            guard abs(drag.translation.width) > abs(drag.translation.height) * 1.5 else { return }
            onWeek(drag.translation.width < 0 ? 1 : -1)
        })
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Week")
        .accessibilityAction(named: "Next week") { onWeek(1) }
        .accessibilityAction(named: "Last week") { onWeek(-1) }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private func dayButton(_ day: Date, _ things: [PlannerTask]) -> some View {
        let isSelected = day == selected
        return Button { onPick(day) } label: {
            VStack(spacing: 2) {
                Text(day.formatted(.dateTime.weekday(.narrow)))
                    .font(Theme.Typeface.micro)
                    .foregroundStyle(Theme.ink.opacity(0.85))
                Text(PlanDay.calendar.component(.day, from: day).formatted())
                    .font(Theme.Typeface.subheadline.weight(day == today || isSelected ? .bold : .medium).monospacedDigit())
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                    .frame(width: 32, height: 32)
                    .background { if isSelected { RoundedRectangle(cornerRadius: 10).fill(.tint) } }
                    .overlay {
                        if day == today, !isSelected { RoundedRectangle(cornerRadius: 10).strokeBorder(.tint, lineWidth: 1.5) }
                    }
                HStack(alignment: .top, spacing: 2) {
                    ForEach(Array(things.prefix(4).enumerated()), id: \.offset) { index, thing in
                        UnevenRoundedRectangle(bottomLeadingRadius: 2, bottomTrailingRadius: 2)
                            .fill(thing.color.color)
                            .frame(width: 7, height: index.isMultiple(of: 2) ? 13 : 10)
                    }
                }
                .frame(height: 20, alignment: .top)
                .padding(.top, 5)
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle(scale: 0.94))
        .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide).month().day())), \(LinePlan.countText(things))")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
