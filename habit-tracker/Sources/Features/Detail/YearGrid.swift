import SwiftUI

/// A year of one habit as dots: a column per week, Monday at the top, filled when it was checked
/// off, a quiet socket on due days that were missed, today outlined in the streak color.
struct YearGrid: View {
    let record: HabitRecord
    let today: Date

    private static let weeks = 53
    private static let gap = Theme.Size.yearGap
    private static let labelWidth = Theme.Size.yearLabelColumn
    private static let monthRow = Theme.Size.yearMonthRow

    @State private var width: CGFloat = 0

    var body: some View {
        Canvas { context, size in
            draw(in: &context, width: size.width)
        }
        .frame(height: height)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("This year")
        .accessibilityValue("\(checkInsThisYear) check-ins in the last 12 months")
    }

    private func cellSize(for width: CGFloat) -> CGFloat {
        max((width - Self.labelWidth - Self.gap * CGFloat(Self.weeks - 1)) / CGFloat(Self.weeks), 1)
    }

    private var height: CGFloat {
        let cell = width > 0 ? cellSize(for: width) : 4
        return Self.monthRow + cell * 7 + Self.gap * 6
    }

    private var firstMonday: Date {
        DayMath.addDays(DayMath.monday(of: today), -(Self.weeks - 1) * 7)
    }

    private var checkInsThisYear: Int {
        let start = DayMath.dayKey(firstMonday)
        return record.done.count { $0 >= start }
    }

    private func draw(in context: inout GraphicsContext, width: CGFloat) {
        let cell = cellSize(for: width)
        var lastMonth = -1

        for (row, label) in [(0, 1), (2, 3), (4, 5)] {
            let text = Text(Weekdays.letter(label)).font(Theme.Typeface.axis).foregroundStyle(Theme.muted)
            context.draw(text, at: CGPoint(x: 0, y: Self.monthRow + CGFloat(row) * (cell + Self.gap) + cell / 2), anchor: .leading)
        }

        for column in 0..<Self.weeks {
            let monday = DayMath.addDays(firstMonday, column * 7)
            let x = Self.labelWidth + CGFloat(column) * (cell + Self.gap)
            let month = DayMath.calendar.component(.month, from: monday)
            if month != lastMonth, DayMath.calendar.component(.day, from: monday) <= 7 {
                let text = Text(monday.formatted(.dateTime.month(.abbreviated))).font(Theme.Typeface.axis).foregroundStyle(Theme.muted)
                context.draw(text, at: CGPoint(x: x, y: 0), anchor: .topLeading)
                lastMonth = month
            }
            for row in 0..<7 {
                let date = DayMath.addDays(monday, row)
                let offset = DayMath.daysBetween(date, today)
                if offset < 0 { continue }
                let rect = CGRect(x: x, y: Self.monthRow + CGFloat(row) * (cell + Self.gap), width: cell, height: cell)
                let dot = Path(ellipseIn: rect)
                let color: Color = StreakMath.isDone(record, on: date)
                    ? Theme.accent
                    : StreakMath.isScheduled(record, on: date) ? Theme.track : Theme.sunken
                context.fill(dot, with: .color(color))
                if offset == 0 {
                    context.stroke(Path(ellipseIn: rect.insetBy(dx: -Theme.Line.hairline, dy: -Theme.Line.hairline)), with: .color(Theme.streak), lineWidth: Theme.Line.mark)
                }
            }
        }
    }
}
