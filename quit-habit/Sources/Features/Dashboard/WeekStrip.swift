import SwiftUI

/// Sunday to Saturday of this week; a checked day shows that day's face.
struct WeekStrip: View {
    let checkIns: [CheckIn]

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(days, id: \.self) { day in
                WeekDay(date: day, checkIn: checkIns.first { Calendar.current.isDate($0.date, inSameDayAs: day) })
                    .frame(maxWidth: .infinity)
            }
        }
        .card(padding: Theme.Spacing.sm)
    }

    private var days: [Date] {
        let calendar = Calendar.current
        let start = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? calendar.startOfDay(for: .now)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }
}
