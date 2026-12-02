import SwiftUI

/// Five weeks of one habit as dots, today still open and outlined in the streak color, so the first
/// screen already shows what the app builds.
struct WelcomeBoard: View {
    private static let weeks = 5
    /// Days missed in the sample month.
    private static let missed: Set<Int> = [3, 11, 12, 20]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 7)

    var body: some View {
        let total = Self.weeks * 7
        let streak = total - 2 - (Self.missed.max() ?? 0)

        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                ForEach(0..<total, id: \.self) { day in
                    let isToday = day == total - 1
                    Circle()
                        .fill(isToday || Self.missed.contains(day) ? Theme.track : Theme.accent)
                        .strokeBorder(isToday ? Theme.streak : .clear, lineWidth: Theme.Line.outline)
                        .aspectRatio(1, contentMode: .fit)
                }
            }
            StreakChip(text: "\(streak) days in a row")
        }
        .padding(Theme.Spacing.md)
        .key()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Five weeks of one habit, \(streak) days in a row")
    }
}
