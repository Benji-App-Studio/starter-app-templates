import SwiftUI

/// The card at the top of Settings: an invitation to Pro, or a thank-you once subscribed.
struct ProBanner: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        if model.entitled {
            // A hidden link under the card keeps the List from adding a second chevron.
            ZStack {
                NavigationLink { SubscriptionView() } label: { EmptyView() }
                    .opacity(0)
                content
                    .allowsHitTesting(false)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
        } else {
            Button { model.presentPaywall() } label: { content }
                .buttonStyle(PressStyle(scale: 0.98))
        }
    }

    private var content: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(decorative: "pro-badge")
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(model.entitled ? "You're on Dayline Pro" : "Try Dayline Pro")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onAccent)
                Text(model.entitled ? "Thank you. Every feature is unlocked."
                                    : "Repeating tasks, custom alerts and every icon.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.onAccent.opacity(0.85))
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(Theme.onAccent.opacity(0.8))
        }
        .padding(Theme.Spacing.md)
        .background(
            LinearGradient(colors: [Theme.nightTop, model.tint], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: .rect(cornerRadius: Theme.Radius.card)
        )
        .contentShape(.rect)
    }
}
