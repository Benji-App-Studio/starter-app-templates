import SwiftUI

/// The card being studied: the front at the top, and after a tap the answer below a divider.
struct StudyCard: View {
    /// Grows the deck's chosen text size with Dynamic Type.
    @ScaledMetric(relativeTo: .title2) private var textScale: CGFloat = 1
    let card: Card
    let appearance: CardAppearance
    let revealed: Bool
    let onSpeak: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            text(card.front)
            if revealed {
                Rectangle()
                    .fill(appearance.style.ink.opacity(0.1))
                    .frame(height: 1)
                    .transition(.opacity)
                text(card.back)
                    .transition(.opacity)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.xl)
        .padding(.top, Theme.Spacing.section + Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(appearance.style.background, in: .rect(cornerRadius: Theme.Radius.flashcard))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.flashcard).strokeBorder(Theme.hairline)
        }
        .overlay(alignment: .topTrailing) {
            Button { onSpeak() } label: {
                Label("Listen", systemImage: "speaker.wave.2")
                    .labelStyle(.iconOnly)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(appearance.style.ink.opacity(0.45))
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.rect)
            }
            .padding(Theme.Spacing.xxs)
        }
    }

    private func text(_ value: String) -> some View {
        Text(value)
            .font(.system(size: appearance.size * textScale, weight: .regular, design: appearance.font.design))
            .foregroundStyle(appearance.style.ink)
            .multilineTextAlignment(appearance.centered ? .center : .leading)
            .frame(maxWidth: .infinity, alignment: appearance.centered ? .center : .leading)
            .minimumScaleFactor(0.5)
    }
}
