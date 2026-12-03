import SwiftUI

/// A tilted card with Dozy and a caption: "You today", "You in a week".
struct BeforeAfterCard: View {
    let image: String
    let caption: String
    let tilt: Double

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 150)
                .accessibilityHidden(true)
            Text(caption)
                .font(Theme.Typeface.cardTitle)
                .foregroundStyle(Theme.onSky)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity)
        .background(Theme.skyCard, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(Theme.skyStroke, lineWidth: Theme.Stroke.hairline)
        }
        .rotationEffect(.degrees(tilt))
        .accessibilityElement(children: .combine)
    }
}
