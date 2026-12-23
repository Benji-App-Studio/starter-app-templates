import SwiftUI

/// Didn't help / Somewhat / Helped for one thing tried. Tapping the picked one clears it.
struct RatingPicker: View {
    let item: ItemRef
    let rating: ReliefRating
    let pick: (ReliefRating) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.sm) {
                ItemArt(uid: item.uid, symbol: item.symbol, size: Theme.Size.miniArt, tint: Theme.accent)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .background(Theme.plate, in: .circle)
                Text(item.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
            }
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
