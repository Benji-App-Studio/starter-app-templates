import SwiftUI

/// The year so far as tiny squares, a column per week: met days in the habit color.
struct YearGrid: View {
    let color: HabitColor
    let isDone: (Date) -> Bool

    private var start: Date {
        DayMath.monday(of: DayMath.calendar.dateInterval(of: .year, for: .now)?.start ?? .now)
    }

    var body: some View {
        let weeks = DayMath.daysBetween(start, .now) / 7 + 1
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: Theme.Size.yearGap) {
                ForEach(0..<weeks, id: \.self) { week in
                    VStack(spacing: Theme.Size.yearGap) {
                        ForEach(0..<7, id: \.self) { day in
                            let date = DayMath.addDays(start, week * 7 + day)
                            RoundedRectangle(cornerRadius: 2)
                                .fill(fill(date))
                                .frame(width: Theme.Size.yearCell, height: Theme.Size.yearCell)
                        }
                    }
                }
            }
        }
        .defaultScrollAnchor(.trailing)
        .scrollIndicators(.hidden)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Year of days")
    }

    private func fill(_ date: Date) -> Color {
        if DayMath.daysBetween(date, .now) < 0 { return .clear }
        return isDone(date) ? color.solid : Theme.track
    }
}
