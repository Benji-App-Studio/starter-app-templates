import SwiftUI

/// The very first page: a greeting and which way to go. No buttons; swiping up starts the feed.
struct WelcomeCard: View {
    let theme: CardTheme
    let name: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            CardBackdrop(theme: theme)
            CardText(text: name.isEmpty ? "Welcome to \(AppConfig.name)" : "Welcome to \(AppConfig.name), \(name)", theme: theme)
                .padding(.horizontal, Theme.Spacing.section)
            VStack(spacing: Theme.Spacing.xs) {
                Spacer()
                Image(systemName: "chevron.up")
                    .font(.title2.weight(.light))
                    .phaseAnimator([false, true]) { arrow, lifted in
                        arrow.offset(y: lifted && !reduceMotion ? -6 : 0)
                    } animation: { _ in
                        .easeInOut(duration: 0.9)
                    }
                Text("Swipe up")
                    .font(Theme.Typeface.subheadline)
            }
            .foregroundStyle(theme.textColor)
            .shadow(color: .black.opacity(theme.lightText ? 0.3 : 0), radius: 5, y: 1)
            .padding(.bottom, FeedLayout.actionsBottom)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Swipe up to begin")
        }
    }
}
