import SwiftUI

/// One side of a card, drawn with the deck's appearance.
struct FlashcardFace: View {
    /// Grows the deck's chosen text size with Dynamic Type.
    @ScaledMetric(relativeTo: .title2) private var textScale: CGFloat = 1
    let text: String
    var caption: String?
    var appearance = CardAppearance()
    var art: String?
    var minHeight: CGFloat = Theme.Size.flashcardHeight

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            if let caption {
                Text(caption.uppercased())
                    .font(Theme.Typeface.micro)
                    .tracking(0.6)
                    .foregroundStyle(appearance.style.ink.opacity(0.55))
                    .frame(maxWidth: .infinity, alignment: appearance.centered ? .center : .leading)
            }
            Spacer(minLength: 0)
            if let art {
                Image(art)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: 150)
                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    .accessibilityHidden(true)
            }
            Text(text)
                .font(.system(size: appearance.size * textScale, weight: .semibold, design: appearance.font.design))
                .foregroundStyle(appearance.style.ink)
                .multilineTextAlignment(appearance.centered ? .center : .leading)
                .frame(maxWidth: .infinity, alignment: appearance.centered ? .center : .leading)
                .minimumScaleFactor(0.5)
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity, minHeight: minHeight)
        .background(appearance.style.background, in: .rect(cornerRadius: Theme.Radius.flashcard))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.flashcard)
                .strokeBorder(Theme.hairline)
        }
        .shadow(color: .black.opacity(0.06), radius: 18, y: 8)
    }
}
