import SwiftUI

/// The top of Settings: the Pro pass with what it unlocks. Before subscribing it offers the free
/// trial and opens the paywall; after, it says thank you.
struct SubscriptionCard: View {
    let isPro: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                if !typeSize.isAccessibilitySize {
                    Image(decorative: "pro-badge")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.proBadge, height: Theme.Size.proBadge * 1.3)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(isPro ? "\(AppConfig.name) Pro" : "Get \(AppConfig.name) Pro")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text(isPro ? "Every drink, friend, challenge and tip" : "Try it free, then decide")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accentInk)
                        .fixedSize(horizontal: false, vertical: true)
                    if isPro {
                        Text("Thank you for helping us grow")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                Spacer(minLength: 0)
                if !isPro { Chevron() }
            }
            .padding(.vertical, Theme.Spacing.xs)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(isPro)
        .accessibilityElement(children: .combine)
    }
}
