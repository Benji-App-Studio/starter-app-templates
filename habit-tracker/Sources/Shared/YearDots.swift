import SwiftUI

/// The last twelve months, a row for each and a dot for each day, this month at the bottom.
struct YearDots: View {
    let level: (Day) -> Double?
    let ink: Color
    let today: Day
    let summary: String

    /// The first day that is shown.
    static func start(_ today: Day) -> Day { today.month(after: -11) }

    var body: some View {
        let first = Self.start(today)
        let months = (0..<12).map { first.month(after: $0) }
        HStack(alignment: .top, spacing: Theme.Spacing.xs) {
            VStack(spacing: 0) {
                ForEach(months, id: \.self) { month in
                    Text(month.start, format: .dateTime.month(.narrow))
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Theme.secondary)
                        .frame(height: 13)
                }
            }
            Canvas { context, size in
                let step = size.width / 31
                for (row, month) in months.enumerated() {
                    for index in 0..<month.daysInMonth {
                        let day = month + index
                        let level = day > today ? nil : level(day)
                        let most = min(step, 13) * 0.86
                        let center = CGPoint(x: (CGFloat(index) + 0.5) * step, y: (CGFloat(row) + 0.5) * 13)
                        if let level, level > 0 {
                            dot(center, most * max(0.4, level.squareRoot()), ink, in: &context)
                        } else {
                            dot(center, level == nil ? 2 : 4, Theme.ghost, in: &context)
                        }
                    }
                }
            }
            .frame(height: 13 * 12)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Last twelve months")
        .accessibilityValue(summary)
    }

    private func dot(_ center: CGPoint, _ size: CGFloat, _ color: Color, in context: inout GraphicsContext) {
        context.fill(Path(ellipseIn: CGRect(x: center.x - size / 2, y: center.y - size / 2, width: size, height: size)), with: .color(color))
    }
}
