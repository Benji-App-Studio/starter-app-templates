import SwiftUI

/// A month grid with practised days filled. Arrows step between months.
struct MonthCalendar: View {
    let stats: Stats
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now

    var body: some View {
        let calendar = Calendar.current
        let days = monthDays(calendar)
        VStack(spacing: Theme.Spacing.sm) {
            HStack {
                Button { shift(-1) } label: {
                    Image(systemName: "chevron.left").frame(width: Theme.Size.tap, height: Theme.Size.tap)
                }
                .accessibilityLabel("Previous month")
                Spacer()
                Text(month.formatted(.dateTime.month(.wide).year()))
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                Button { shift(1) } label: {
                    Image(systemName: "chevron.right").frame(width: Theme.Size.tap, height: Theme.Size.tap)
                }
                .disabled(calendar.isDate(month, equalTo: .now, toGranularity: .month))
                .accessibilityLabel("Next month")
            }
            .foregroundStyle(Theme.accent)
            let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
            LazyVGrid(columns: columns, spacing: 6) {
                ForEach(Array(weekdaySymbols(calendar).enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.muted)
                }
                ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                    if let day {
                        let done = stats.practiced(on: day)
                        let today = calendar.isDateInToday(day)
                        Text("\(calendar.component(.day, from: day))")
                            .font(Theme.Typeface.callout.monospacedDigit())
                            .foregroundStyle(done ? .white : Theme.ink)
                            .frame(maxWidth: .infinity, minHeight: 34)
                            .background {
                                if done { Circle().fill(Theme.breathGradient) }
                                if today && !done { Circle().strokeBorder(Theme.accent, lineWidth: 1.5) }
                            }
                            .accessibilityLabel("\(day.formatted(date: .long, time: .omitted))\(done ? ", practised" : "")")
                    } else {
                        Color.clear.frame(minHeight: 34)
                    }
                }
            }
        }
        .card()
        .animation(Motion.quick, value: month)
    }

    private func shift(_ months: Int) {
        if let next = Calendar.current.date(byAdding: .month, value: months, to: month) { month = next }
    }

    private func weekdaySymbols(_ calendar: Calendar) -> [String] {
        let symbols = calendar.veryShortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }

    /// Leading blanks for the first weekday, then each day of the month.
    private func monthDays(_ calendar: Calendar) -> [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let weekday = calendar.component(.weekday, from: month)
        let blanks = (weekday - calendar.firstWeekday + 7) % 7
        let days: [Date?] = range.compactMap { calendar.date(byAdding: .day, value: $0 - 1, to: month) }
        return Array(repeating: nil, count: blanks) + days
    }
}
