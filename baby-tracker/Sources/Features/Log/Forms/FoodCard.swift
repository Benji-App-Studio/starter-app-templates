import SwiftUI

/// One food in a solids entry. Collapsed it reads "Fruit • Some, Liked, Steamed"; open it shows the choices,
/// notes for that food and the allergic reaction switch.
struct FoodCard: View {
    @Binding var food: FoodLog
    let isExpanded: Bool
    let toggle: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var summary: String {
        let picks = [
            food.amount.flatMap(FoodAmount.init)?.title,
            food.reaction.flatMap(FoodReaction.init)?.title,
            food.texture.flatMap(FoodTexture.init)?.title,
        ].compactMap(\.self)
        return picks.isEmpty ? food.category : "\(food.category) • \(picks.joined(separator: ", "))"
    }

    var body: some View {
        VStack(spacing: 0) {
            Button(action: toggle) {
                HStack(spacing: Theme.Spacing.sm) {
                    ArtIcon(name: FoodsConfig.icon(for: food.name), size: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(food.name).font(Theme.Typeface.rowLabel).foregroundStyle(Theme.ink)
                        Text(summary).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                    }
                    Spacer(minLength: Theme.Spacing.xs)
                    if food.allergic {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(Theme.destructive)
                            .accessibilityLabel("Allergic reaction")
                    }
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Theme.ink)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding(Theme.Spacing.md)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityValue(isExpanded ? "Open" : "Closed")

            if isExpanded {
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        ChoiceRow<FoodAmount>(selection: $food.amount, size: 44)
                        ChoiceRow<FoodReaction>(selection: $food.reaction, size: 44)
                        ChoiceRow<FoodTexture>(selection: $food.texture, size: 44)
                    }
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.bottom, Theme.Spacing.md)
                    hairline
                    NotesField(label: "Notes for \(food.name)", text: $food.notes)
                    hairline
                    ToggleRow(label: "Allergic Reaction", isOn: $food.allergic)
                }
                .transition(Motion.rowTransition(reduceMotion: reduceMotion))
            }
        }
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.field))
        .overlay { RoundedRectangle(cornerRadius: Theme.Radius.field).strokeBorder(Theme.hairline, lineWidth: 1) }
        .clipShape(.rect(cornerRadius: Theme.Radius.field))
    }

    private var hairline: some View {
        Rectangle().fill(Theme.hairline).frame(height: 1)
    }
}
