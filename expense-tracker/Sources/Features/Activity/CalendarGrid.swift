import SwiftUI

/// The days of a period. The darker the rose under a day, the more went out on it. A tap shows only
/// that day, a second tap all of them.
struct CalendarGrid: View {
    @Environment(AppModel.self) private var model
    let period: Period
    let entries: [Entry]
    @Binding var selected: Date?

    var body: some View {
        var calendar = Calendar.current
        calendar.firstWeekday = model.firstWeekday
        let days = period.days(calendar: calendar)
        let lead = days.first.map { (calendar.component(.weekday, from: $0) - calendar.firstWeekday + 7) % 7 } ?? 0
        let spent = Dictionary(grouping: entries.filter { $0.kind == .expense }) { calendar.startOfDay(for: $0.date) }
            .mapValues { $0.reduce(0) { $0 + $1.amount } }
        let most = max(spent.values.max() ?? 0, 1)
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 2) {
            ForEach(0..<7, id: \.self) { index in
                Text(calendar.veryShortStandaloneWeekdaySymbols[(index + calendar.firstWeekday - 1) % 7])
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: 24)
                    .accessibilityHidden(true)
            }
            ForEach(0..<lead, id: \.self) { index in
                Color.clear.frame(height: Theme.Size.hit).id("lead-\(index)").accessibilityHidden(true)
            }
            ForEach(days, id: \.self) { day in cell(day, spent: spent[day] ?? 0, most: most, calendar: calendar) }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .card(padding: Theme.Spacing.sm)
        .sensoryFeedback(.selection, trigger: selected) { _, _ in model.haptics }
    }

    private func cell(_ day: Date, spent: Double, most: Double, calendar: Calendar) -> some View {
        let isSelected = selected.map { calendar.isDate($0, inSameDayAs: day) } ?? false
        let isToday = calendar.isDate(day, inSameDayAs: model.today)
        return Button {
            withAnimation(Motion.quick) { selected = isSelected ? nil : day }
        } label: {
            Text(calendar.component(.day, from: day), format: .number)
                .font(Theme.Typeface.callout.monospacedDigit().weight(isToday ? .bold : .regular))
                .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                .frame(width: 36, height: 36)
                .background {
                    if isSelected {
                        Circle().fill(Theme.accent)
                    } else if spent > 0 {
                        Circle().fill(Theme.accent.opacity(0.1 + 0.32 * (spent / most).squareRoot()))
                    }
                }
                .overlay { if isToday, !isSelected { Circle().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.selected) } }
                .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
        .accessibilityValue(spent > 0 ? "Spent \(model.money(spent))" : "Nothing spent")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
