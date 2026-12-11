import SwiftUI

/// A quiet quote before the welcome step, as in the reference. Leaves on its own, or on a tap.
struct LaunchQuote: View {
    let finish: () -> Void
    @State private var isShown = false

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: "quote.opening")
                .font(.title)
                .foregroundStyle(Theme.accent)
                .accessibilityHidden(true)
            Text(OnboardingConfig.launchQuote.text)
                .font(Theme.Typeface.quote)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(OnboardingConfig.launchQuote.author.uppercased())
                .font(Theme.Typeface.label)
                .tracking(1.5)
                .foregroundStyle(Theme.muted)
        }
        .padding(.horizontal, Theme.Spacing.xxl)
        .opacity(isShown ? 1 : 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(.rect)
        .onTapGesture(perform: finish)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Continues to the welcome screen")
        .task {
            withAnimation(Motion.screen) { isShown = true }
            try? await Task.sleep(for: Motion.quoteHold)
            guard !Task.isCancelled else { return }
            finish()
        }
    }
}
