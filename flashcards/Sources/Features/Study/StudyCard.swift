import SwiftUI

/// The card being studied: the front, and after a tap the answer below a divider.
struct StudyCard: View {
    /// Grows the deck's chosen text size with Dynamic Type.
    @ScaledMetric(relativeTo: .title2) private var textScale: CGFloat = 1
    let card: Card
    let appearance: CardAppearance
    let revealed: Bool
    let onSpeak: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            HStack {
                Spacer()
                Button { onSpeak() } label: {
                    Label("Listen", systemImage: "speaker.wave.2.fill")
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Theme.accent)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .contentShape(.rect)
                }
            }
            Spacer(minLength: 0)
            text(card.front)
            if revealed {
                Rectangle()
                    .fill(appearance.style.ink.opacity(0.12))
                    .frame(height: 1)
                    .transition(.opacity)
                text(card.back)
                    .transition(.opacity)
            } else {
                Text("Tap to show answer")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(appearance.style.ink.opacity(0.45))
                    .transition(.opacity)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.xl)
        .padding(.top, Theme.Spacing.xs)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.flashcardHeight)
        .background(appearance.style.background, in: .rect(cornerRadius: Theme.Radius.flashcard))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.flashcard).strokeBorder(Theme.hairline)
        }
        .shadow(color: .black.opacity(0.07), radius: 20, y: 10)
    }

    private func text(_ value: String) -> some View {
        Text(value)
            .font(.system(size: appearance.size * textScale, weight: .semibold, design: appearance.font.design))
            .foregroundStyle(appearance.style.ink)
            .multilineTextAlignment(appearance.centered ? .center : .leading)
            .frame(maxWidth: .infinity, alignment: appearance.centered ? .center : .leading)
            .minimumScaleFactor(0.5)
    }
}
