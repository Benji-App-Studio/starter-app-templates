import SwiftUI

/// Twelve small months of the current year. Tap one to open it.
struct YearGrid: View {
    let math: CycleMath
    let logs: [Date: DayLog]
    let showsFertility: Bool
    let onPick: (Date) -> Void

    private var months: [Date] {
        let start = DayKey.calendar.dateInterval(of: .year, for: .now)?.start ?? .now
        return (0..<12).map { DayKey.addMonths($0, to: start) }
    }

    private let columns = [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible(), spacing: Theme.Spacing.sm)]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text(Date.now.formatted(.dateTime.year()))
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(months, id: \.self) { month in
                    Button { onPick(month) } label: {
                        MiniMonth(month: month, math: math, logs: logs, showsFertility: showsFertility)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(month.formatted(.dateTime.month(.wide)))
                }
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
