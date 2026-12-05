import SwiftUI

/// The card as it is shared and saved: the theme, the words, and the app's mark if asked for.
struct ShareCardView: View {
    let card: SharedCard
    let watermark: Bool

    var body: some View {
        ZStack {
            CardBackdrop(theme: card.theme)
            VStack(spacing: Theme.Spacing.md) {
                CardText(text: card.item.text, theme: card.theme, baseSize: 24)
                if watermark {
                    HStack(spacing: Theme.Spacing.xxs) {
                        Image("emblem-mark")
                            .resizable()
                            .frame(width: 14, height: 14)
                        Text(AppConfig.name)
                            .font(.system(size: 11, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(card.theme.textColor)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.vertical, Theme.Spacing.xxs)
                    .background(card.theme.textColor.opacity(0.18), in: .capsule)
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                }
            }
            .padding(.horizontal, Theme.Spacing.xl)
        }
        .frame(width: Theme.Size.shareCard.width, height: Theme.Size.shareCard.height)
        .dynamicTypeSize(.large)
    }
}
