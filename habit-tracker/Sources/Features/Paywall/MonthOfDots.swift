import SwiftUI

/// The paywall's one entrance: thirty days as dots on the board, filling in once, one after another.
/// Day one is outlined in the streak color. Under Reduce Motion the month is simply full.
struct MonthOfDots: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var filled = 0

    private static let days = 30
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: 10)

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                ForEach(0..<Self.days, id: \.self) { day in
                    Circle()
                        .fill(day < filled ? Theme.accent : Theme.track)
                        .strokeBorder(day == 0 ? Theme.streak : .clear, lineWidth: Theme.Line.outline)
                        .aspectRatio(1, contentMode: .fit)
                }
            }
            Text("Your next 30 days")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .padding(Theme.Spacing.md)
        .key()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Your next 30 days as dots")
        .task { await fill() }
    }

    private func fill() async {
        guard !reduceMotion else {
            filled = Self.days
            return
        }
        for day in 1...Self.days {
            try? await Task.sleep(for: Motion.dotFillInterval)
            if Task.isCancelled { return }
            withAnimation(Motion.quick) { filled = day }
        }
    }
}
