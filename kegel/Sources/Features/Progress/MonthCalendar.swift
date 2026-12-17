import SwiftUI

/// This month as a grid: trained days are filled ember, today is outlined.
struct MonthCalendar: View {
    let activeDays: Set<Date>

    private let calendar = Calendar.current

    private var monthLabel: String {
        let count = activeDays.filter { calendar.isDate($0, equalTo: .now, toGranularity: .month) }.count
        return count == 1 ? "Trained on 1 day this month" : "Trained on \(count) days this month"
    }

    private var cells: [Date?] {
        let today = calendar.startOfDay(for: .now)
        guard let month = calendar.dateInterval(of: .month, for: today),
              let count = calendar.range(of: .day, in: .month, for: today)?.count else { return [] }
        let firstWeekday = calendar.component(.weekday, from: month.start)
        let leading = (firstWeekday - calendar.firstWeekday + 7) % 7
        let days = (0..<count).compactMap { calendar.date(byAdding: .day, value: $0, to: month.start) }
        return Array(repeating: nil, count: leading) + days
    }

    private var weekdaySymbols: [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let start = calendar.firstWeekday - 1
        return Array(symbols[start...] + symbols[..<start])
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(Date.now, format: .dateTime.month(.wide).year())
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xxs), count: 7)
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xxs) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.faint)
                }
                ForEach(Array(cells.enumerated()), id: \.offset) { _, day in
                    if let day {
                        cell(day)
                    } else {
                        Color.clear.frame(height: Theme.Size.dayCell)
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(monthLabel)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .card(padding: Theme.Spacing.lg)
    }

    private func cell(_ day: Date) -> some View {
        let active = activeDays.contains(day)
        let isToday = calendar.isDateInToday(day)
        return Text(day, format: .dateTime.day())
            .font(Theme.Typeface.caption.monospacedDigit())
            .foregroundStyle(active ? Theme.onAccent : (day > .now ? Theme.faint : Theme.ink))
            .frame(maxWidth: .infinity, minHeight: Theme.Size.dayCell)
            .background(active ? Theme.accent : .clear, in: .circle)
            .overlay {
                if isToday && !active {
                    Circle().strokeBorder(Theme.accent, lineWidth: Theme.Stroke.selected)
                }
            }
    }
}
