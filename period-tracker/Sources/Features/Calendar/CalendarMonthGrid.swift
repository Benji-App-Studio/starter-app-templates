import SwiftUI

/// The weekday row and the days of one month, each marked by what is logged or predicted.
struct CalendarMonthGrid: View {
    let month: Date
    let math: CycleMath
    let logs: [Date: DayLog]
    let showsFertility: Bool
    @Binding var selected: Date

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            HStack(spacing: 0) {
                ForEach(Array(DayKey.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity)
                }
            }
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xxs) {
                ForEach(Array(DayKey.grid(for: month).enumerated()), id: \.offset) { _, day in
                    if let day {
                        let log = logs[day]
                        CalendarDayCell(
                            day: day,
                            info: math.info(for: day, loggedPeriod: log?.isPeriod ?? false),
                            hasDetails: log?.hasDetails ?? false,
                            showsFertility: showsFertility,
                            isSelected: day == selected
                        ) {
                            selected = day
                        }
                    } else {
                        Color.clear.frame(height: Theme.Size.dayCell + 8)
                    }
                }
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
