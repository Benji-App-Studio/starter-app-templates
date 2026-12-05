import SwiftUI

/// One full-screen card: the theme, the words, and the share and heart buttons beneath them.
/// Double tap anywhere to favorite.
struct FeedPage: View {
    let item: FeedItem
    let theme: CardTheme
    let isFavorite: Bool
    let showsHint: Bool
    let onShare: () -> Void
    let onFavorite: () -> Void
    let onDoubleTap: () -> Void

    var body: some View {
        ZStack {
            CardBackdrop(theme: theme)
            CardText(text: item.text, theme: theme)
                .padding(.horizontal, Theme.Spacing.section)
                .padding(.top, FeedLayout.textTop)
                .padding(.bottom, FeedLayout.textBottom)
            VStack(spacing: Theme.Spacing.sm) {
                Spacer()
                HStack(spacing: FeedLayout.actionGap) {
                    Button("Share", systemImage: "square.and.arrow.up", action: onShare)
                    Button(isFavorite ? "Remove from favorites" : "Add to favorites",
                           systemImage: isFavorite ? "heart.fill" : "heart", action: onFavorite)
                        .contentTransition(.symbolEffect(.replace))
                }
                .labelStyle(.iconOnly)
                .font(.system(size: FeedLayout.actionIcon, weight: .regular))
                .buttonStyle(FeedActionStyle())
                Text("Swipe up")
                    .font(Theme.Typeface.subheadline)
                    .opacity(showsHint ? 0.9 : 0)
                    .accessibilityHidden(!showsHint)
            }
            .foregroundStyle(theme.textColor)
            .shadow(color: .black.opacity(theme.lightText ? 0.3 : 0), radius: 5, y: 1)
            .padding(.bottom, FeedLayout.actionsBottom)
        }
        .contentShape(.rect)
        .onTapGesture(count: 2, perform: onDoubleTap)
        .accessibilityElement(children: .contain)
    }
}

/// Distances inside a feed page, measured from the physical screen edges because pages run
/// under the status bar and the home indicator.
enum FeedLayout {
    static let textTop: CGFloat = 130
    static let textBottom: CGFloat = 250
    static let actionsBottom: CGFloat = 112
    static let actionGap: CGFloat = 40
    static let actionIcon: CGFloat = 26
}

/// A bare icon with a full 44 pt target.
private struct FeedActionStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            .contentShape(.rect)
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(Motion.press, value: configuration.isPressed)
    }
}
