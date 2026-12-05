import SwiftUI

/// One food in a solids entry. Collapsed it reads "Fruit • Some, Liked, Steamed"; open it shows the choices.
struct FoodCard: View {
    @Binding var food: FoodLog
    let isExpanded: Bool
    let toggle: () -> Void
    let remove: () -> Void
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
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Button(action: toggle) {
                HStack(spacing: Theme.Spacing.sm) {
                    ArtIcon(name: FoodsConfig.icon(for: food.name), size: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(food.name).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                        Text(summary).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                    }
                    Spacer()
                    if food.allergic {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(Theme.destructive)
                            .accessibilityLabel("Allergic reaction")
                    }
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ChoiceRow<FoodAmount>(selection: $food.amount, size: 50)
                    ChoiceRow<FoodReaction>(selection: $food.reaction, size: 50)
                    ChoiceRow<FoodTexture>(selection: $food.texture, size: 50)
                    NotesField(label: "Notes for \(food.name)", text: $food.notes, minLines: 1)
                    FormGroup { ToggleRow(label: "Allergic Reaction", isOn: $food.allergic) }
                    Button("Remove \(food.name)", role: .destructive, action: remove)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .frame(minHeight: Theme.Size.minTap)
                }
                .transition(Motion.rowTransition(reduceMotion: reduceMotion))
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Tint.feed.opacity(0.35), in: .rect(cornerRadius: Theme.Radius.control))
        .clipped()
    }
}
