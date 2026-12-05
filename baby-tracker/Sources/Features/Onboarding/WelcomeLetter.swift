import SwiftUI

/// A short note from the team before the app opens.
struct WelcomeLetter: View {
    let name: String
    /// Someone who already subscribed (and then deleted their data) isn't told about a free week.
    let subscribed: Bool
    let start: () -> Void

    private var greeting: String {
        let first = name.trimmingCharacters(in: .whitespaces)
        return first.isEmpty ? "Welcome to the nest" : "Welcome to the nest, \(first)"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Image("art-welcome")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 240)
                    .frame(maxWidth: .infinity)
                    .clipShape(.rect(cornerRadius: Theme.Radius.card))
                    .contentShape(.rect(cornerRadius: Theme.Radius.card))
                    .accessibilityHidden(true)
                Text(greeting)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("The first months are a blur of feeds, naps and changes. You don't have to hold all of it in your head.")
                    Text("Log what happens with a tap or two. Nestling keeps the times, shows you the patterns, and nudges you when a timer has been running too long.")
                    Text(subscribed
                         ? "Everything you write stays on this iPhone. We hope it gives you a little more room to just be with your baby."
                         : "Your first week is free, and everything you write stays on this iPhone. We hope it gives you a little more room to just be with your baby.")
                }
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
                .lineSpacing(4)
                Text("With care,\nthe Nestling team")
                    .font(Theme.Typeface.body.italic())
                    .foregroundStyle(Theme.secondary)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.lg)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Start Now", fill: Theme.apricot, foreground: Theme.onApricot, action: start)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
        }
    }
}
