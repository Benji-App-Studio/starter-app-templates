import SwiftUI

/// A short note from the team before the app opens: greeting, the nursery picture, the note and Start.
struct WelcomeLetter: View {
    let name: String
    /// Someone who already subscribed (and then deleted their data) isn't told about a free week.
    let subscribed: Bool
    let start: () -> Void

    private var greeting: String {
        let first = name.trimmingCharacters(in: .whitespaces)
        return first.isEmpty ? "Welcome to the nest!" : "Welcome to the nest, \(first)!"
    }

    /// One block of text, so VoiceOver reads the note once, top to bottom.
    private var note: String {
        let close = subscribed
            ? "Everything you write stays on this iPhone."
            : "Your first week is free, and everything you write stays on this iPhone."
        return """
        The first months are a blur of feeds, naps and changes. You don't have to hold all of it in your head.

        Log what happens with a tap or two. \(AppConfig.name) keeps the times, shows you the patterns, and nudges you when a timer has been running too long.

        \(close) We hope it gives you a little more room to just be with your baby.
        """
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text(greeting)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Image("art-welcome")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 230)
                    .frame(maxWidth: .infinity)
                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(note)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("With care, the \(AppConfig.name) team")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                }
                .accessibilityElement(children: .combine)
                PrimaryButton(title: "Start Now", fill: Theme.apricot, foreground: Theme.onApricot, action: start)
                    .padding(.top, Theme.Spacing.md)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.section)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            OnboardingHeader()
        }
    }
}
