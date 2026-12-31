import SwiftUI

/// A look on one of our photos, in a tall card: a "Lab pick" tag on the lab's own, the name and
/// what goes into it underneath.
struct MixCard: View {
    let name: String
    let line: String
    let scene: String
    let recipe: EditRecipe
    let isPick: Bool
    let isLocked: Bool
    /// Fixed width in a row; nil fills a grid column.
    let width: CGFloat?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Color.clear
                    .aspectRatio(0.78, contentMode: .fit)
                    .overlay { ScenePhoto(name: scene, recipe: cardRecipe, maxPixel: 500) }
                    .clipShape(.rect(cornerRadius: Theme.Radius.cell))
                    .overlay(alignment: .topLeading) {
                        if isPick {
                            Text("Lab pick")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(Theme.onAccent)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, 4)
                                .background(Theme.accent, in: .capsule)
                                .padding(Theme.Spacing.xs)
                                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if isLocked { ProBadge().padding(Theme.Spacing.xs) }
                    }
                    // The photo itself lets touches through.
                    .contentShape(.rect)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text(line)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(2, reservesSpace: true)
                }
            }
            .frame(width: width)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isLocked ? "Pro" : "")
        .accessibilityHint("Pick a photo to use this look")
    }

    /// The card shows the look without a crop, so every card keeps the same shape.
    private var cardRecipe: EditRecipe {
        var card = recipe
        card.crop = .original
        card.frame = .none
        return card
    }
}
