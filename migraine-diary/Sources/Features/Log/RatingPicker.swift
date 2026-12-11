import SwiftUI

/// Didn't help / Somewhat / Helped for one thing tried. Tapping the picked one clears it.
struct RatingPicker: View {
    let name: String
    let symbol: String
    let rating: ReliefRating
    let pick: (ReliefRating) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label(name, systemImage: symbol)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(ReliefRating.choices) { choice in
                    ChoiceChip(title: choice.title, symbol: choice.symbol, isSelected: rating == choice) {
                        pick(choice)
                    }
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .card(padding: Theme.Spacing.sm)
        .sensoryFeedback(.selection, trigger: rating)
    }
}
