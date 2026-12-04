import SwiftUI

/// The top of Settings: Pro's offer with the character, or a thank-you once subscribed.
struct SubscriptionCard: View {
    let isPro: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(isPro ? "You are a hydration hero" : "Get \(AppConfig.name) Pro")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(.white)
                    Text(isPro ? "Every drink, character, challenge and tip is yours." : "All drinks, characters, challenges and tips.")
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                    if !isPro {
                        Text("TRY IT FREE")
                            .font(Theme.Typeface.tinyLabel)
                            .foregroundStyle(Theme.accentInk)
                            .padding(.horizontal, Theme.Spacing.sm)
                            .padding(.vertical, Theme.Spacing.xs)
                            .background(.white, in: .capsule)
                            .padding(.top, Theme.Spacing.xs)
                    }
                }
                Spacer(minLength: 0)
                Image("pip-jump")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 96, height: 110)
                    .accessibilityHidden(true)
            }
            .padding(Theme.Spacing.md)
            .background(Theme.accent.gradient, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle())
        .disabled(isPro)
    }
}
