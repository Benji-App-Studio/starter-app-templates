import SwiftUI

/// The period as a month grid under the month in script: weekday initials, then each day with a
/// green dot when it has spending. Today sits on a rose wash.
/// Tapping a day narrows the list to it; tapping it again shows the whole period.
struct CalendarGrid: View {
    @Environment(AppModel.self) private var model
    let period: Period
    let entries: [Entry]
    @Binding var selected: Date?

    var body: some View {
        let calendar = calendarWithWeekday
        let days = period.days(calendar: calendar)
        let lead = days.first.map { (calendar.component(.weekday, from: $0) - calendar.firstWeekday + 7) % 7 } ?? 0
        let spent = Dictionary(grouping: entries.filter { $0.kind == .expense }) { calendar.startOfDay(for: $0.date) }
            .mapValues { $0.reduce(0) { $0 + $1.amount } }
        let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

        VStack(spacing: Theme.Spacing.xs) {
            ScriptTitle(period.start.formatted(.dateTime.month(.wide)))
                .frame(maxWidth: .infinity)
            LazyVGrid(columns: columns, spacing: 0) {
                ForEach(0..<7, id: \.self) { index in
                    Text(calendar.veryShortStandaloneWeekdaySymbols[(index + calendar.firstWeekday - 1) % 7])
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, minHeight: 24)
                        .accessibilityHidden(true)
                }
                ForEach(0..<lead, id: \.self) { _ in Color.clear.frame(height: Theme.Size.hit) }
                ForEach(days, id: \.self) { day in
                    cell(day, spent: spent[day] ?? 0, calendar: calendar)
                }
            }
        }
        .padding(.bottom, Theme.Spacing.xs)
    }

    private func cell(_ day: Date, spent: Double, calendar: Calendar) -> some View {
        let isSelected = selected.map { calendar.isDate($0, inSameDayAs: day) } ?? false
        let isToday = calendar.isDateInToday(day)
        return Button {
            selected = isSelected ? nil : day
        } label: {
            VStack(spacing: 2) {
                Text(calendar.component(.day, from: day), format: .number)
                    .font(Theme.Typeface.callout.monospacedDigit().weight(isToday ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Theme.onAccent : Theme.ink)
                    .frame(width: 32, height: 32)
                    .background {
                        if isSelected {
                            Circle().fill(Theme.accent)
                        } else if isToday {
                            Circle().fill(Theme.accentWash)
                                .overlay { Circle().strokeBorder(Theme.accent.opacity(0.6), lineWidth: Theme.Stroke.hairline) }
                        }
                    }
                Circle()
                    .fill(spent > 0 ? Theme.positive : .clear)
                    .frame(width: 4, height: 4)
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.hit + 4)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
        .accessibilityValue(spent > 0 ? "Spent \(model.money(spent))" : "No spending")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var calendarWithWeekday: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = model.firstWeekday
        return calendar
    }
}
