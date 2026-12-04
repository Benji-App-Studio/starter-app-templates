import SwiftUI

struct MealChoiceVisual: View {
    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            plate("plate-salad", "Plan idea", 460, highlighted: true)
            plate("plate-burger", "Other meal", 980, highlighted: false)
        }
    }

    private func plate(_ image: String, _ title: String, _ kcal: Int, highlighted: Bool) -> some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(image).resizable().scaledToFit().frame(height: Theme.Size.tile + 24)
                .accessibilityHidden(true)
            Text(title).font(Theme.Typeface.headline).foregroundStyle(highlighted ? Theme.accent : Theme.muted)
            Text("\(kcal) kcal")
                .font(Theme.Typeface.stat)
                .foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(highlighted ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
        }
        .accessibilityElement(children: .combine)
    }
}
