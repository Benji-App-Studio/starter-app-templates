import SwiftUI

/// Monday to Sunday with a flame on each day that had practice; today is ringed.
struct WeekStrip: View {
    let week: [(date: Date, practiced: Bool)]

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(week, id: \.date) { day in
                let isToday = Calendar.current.isDateInToday(day.date)
                VStack(spacing: Theme.Spacing.xxs) {
                    Text(day.date.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.Typeface.small.weight(.semibold))
                        .foregroundStyle(isToday ? Theme.ink : Theme.muted)
                    Image(systemName: day.practiced ? "flame.fill" : "circle")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(day.practiced ? Theme.ember : Theme.track)
                        .frame(width: Theme.Size.iconWell * 0.8, height: Theme.Size.iconWell * 0.8)
                        .background(day.practiced ? Theme.emberDeep : Theme.well, in: .circle)
                        .overlay(Circle().stroke(isToday ? Theme.ember : .clear, lineWidth: Theme.Stroke.selected))
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.date.formatted(.dateTime.weekday(.wide))), \(day.practiced ? "practiced" : "no practice")")
            }
        }
        .card(padding: Theme.Spacing.sm)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
