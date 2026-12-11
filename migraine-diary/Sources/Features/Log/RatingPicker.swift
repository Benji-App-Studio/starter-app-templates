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
            ChipRow { chips }
        }
        .card(padding: Theme.Spacing.sm)
        .sensoryFeedback(.selection, trigger: rating)
    }

    /// The three choices.
    private var chips: some View {
        ForEach(ReliefRating.choices) { choice in
            ChoiceChip(title: choice.title, symbol: choice.symbol, isSelected: rating == choice) {
                pick(choice)
            }
        }
    }
}
