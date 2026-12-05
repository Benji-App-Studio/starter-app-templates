import SwiftUI

/// "A Timeline of your day": three sample tasks drawn with the app's own rows.
struct IntroTimelineArt: View {
    private let rows: [(String, String, TaskColor, String, Int)] = [
        ("cart.fill", "Buy Groceries", .apricot, "11:00–11:45 AM", 45),
        ("frying.pan.fill", "Prepare Food", .sage, "12:00–12:30 PM", 30),
        ("fork.knife", "Eat Lunch", .coral, "12:30–1:00 PM", 30),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                HStack(alignment: .top, spacing: Theme.Spacing.md) {
                    VStack(spacing: 0) {
                        TaskIcon(symbol: row.0, color: row.2.color, height: CGFloat(row.4) * 1.1)
                        if index < rows.count - 1 {
                            DashedConnector(color: row.2.color.opacity(0.5)).frame(height: 18)
                        }
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(row.3).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                        Text(row.1).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                    }
                    Spacer()
                    Circle().strokeBorder(row.2.color, lineWidth: 2).frame(width: 26, height: 26)
                }
            }
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityHidden(true)
    }
}
