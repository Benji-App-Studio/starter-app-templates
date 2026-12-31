import SwiftUI

/// The days of one month in six weeks, so every month has the same height. Days in a row are joined.
struct MonthGrid: View {
    let month: Date
    let streak: Streak

    private let calendar = Calendar.current

    var body: some View {
        let cells = days
        Grid(horizontalSpacing: 0, verticalSpacing: 4) {
            ForEach(0..<6, id: \.self) { week in
                GridRow {
                    ForEach(0..<7, id: \.self) { column in
                        if let day = cells[week * 7 + column] {
                            cell(day, column: column)
                        } else {
                            Color.clear.frame(maxWidth: .infinity).frame(height: 36)
                        }
                    }
                }
            }
        }
    }

    private var days: [Date?] {
        let count = calendar.range(of: .day, in: .month, for: month)?.count ?? 0
        let leading = (calendar.component(.weekday, from: month) - calendar.firstWeekday + 7) % 7
        return (0..<42).map { index in
            let day = index - leading
            return (0..<count).contains(day) ? calendar.date(byAdding: .day, value: day, to: month) : nil
        }
    }

    private func isActive(_ day: Date, offset: Int) -> Bool {
        guard let other = calendar.date(byAdding: .day, value: offset, to: day),
              calendar.isDate(other, equalTo: month, toGranularity: .month) else { return false }
        return streak.isActive(other)
    }

    private func cell(_ day: Date, column: Int) -> some View {
        let active = streak.isActive(day)
        let isToday = calendar.isDateInToday(day)
        let joinsLeft = active && column > 0 && isActive(day, offset: -1)
        let joinsRight = active && column < 6 && isActive(day, offset: 1)
        return Text(day, format: .dateTime.day())
            .font(Theme.Typeface.callout.weight(active || isToday ? .bold : .regular))
            .monospacedDigit()
            .foregroundStyle(active ? Color.white : day > .now ? Theme.muted : Theme.ink)
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .background {
                if active {
                    UnevenRoundedRectangle(topLeadingRadius: joinsLeft ? 0 : 11, bottomLeadingRadius: joinsLeft ? 0 : 11,
                                           bottomTrailingRadius: joinsRight ? 0 : 11, topTrailingRadius: joinsRight ? 0 : 11)
                        .fill(Theme.flame)
                        .padding(.leading, joinsLeft ? 0 : 4)
                        .padding(.trailing, joinsRight ? 0 : 4)
                }
            }
            .overlay {
                if isToday && !active {
                    RoundedRectangle(cornerRadius: 11).strokeBorder(Theme.accent, lineWidth: 2).padding(.horizontal, 4)
                }
            }
            .accessibilityLabel("\(day.formatted(date: .long, time: .omitted)), \(active ? "studied" : "no study")")
    }
}
