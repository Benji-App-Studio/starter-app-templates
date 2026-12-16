import SwiftUI

/// A tilted painted card with Dozy and a gold caption on top: "You today", "You in a week".
struct BeforeAfterCard: View {
    let image: String
    let caption: String
    let colors: [Color]
    let tilt: Double

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(caption)
                .font(Theme.Typeface.cardTitle)
                .foregroundStyle(Theme.moon)
                .padding(.top, Theme.Spacing.md)
            Image(decorative: image)
                .resizable()
                .scaledToFit()
                .padding(.horizontal, Theme.Spacing.sm)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom), in: .rect(cornerRadius: Theme.Radius.card))
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .shadow(color: .black.opacity(0.35), radius: 16, y: 8)
        .rotationEffect(.degrees(tilt))
        .accessibilityElement(children: .combine)
    }
}
