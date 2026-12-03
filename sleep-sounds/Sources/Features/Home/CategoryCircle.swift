import SwiftUI

/// A shelf of sounds as a round illustration with its name: the row on Home.
struct CategoryCircle: View {
    let category: SoundCategory
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xs) {
                Image(decorative: SoundLibrary.sound(category.cover).icon)
                    .resizable()
                    .scaledToFit()
                    .padding(Theme.Spacing.sm)
                    .frame(width: Theme.Size.categoryCircle, height: Theme.Size.categoryCircle)
                    .background(Theme.tile, in: .circle)
                    .accessibilityHidden(true)
                Text(category.title)
                    .font(Theme.Typeface.caption.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(width: Theme.Size.categoryCircle + Theme.Spacing.md)
        }
        .buttonStyle(PressStyle())
    }
}
