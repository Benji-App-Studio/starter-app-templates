import SwiftUI

/// "Subscribed Successfully", with a seal that draws itself once. The X or the button moves on.
struct SubscribedView: View {
    let onClose: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 64))
                .foregroundStyle(Theme.sage)
                .frame(width: Theme.Size.stepArt * 0.7, height: Theme.Size.stepArt * 0.7)
                .background(Theme.sageSoft, in: .circle)
                .scaleEffect(shown || reduceMotion ? 1 : 0.8)
                .opacity(shown ? 1 : 0)
                .accessibilityHidden(true)
            VStack(spacing: Theme.Spacing.xs) {
                Text(PaywallConfig.subscribedTitle)
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(PaywallConfig.subscribedText)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            Spacer()
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Spacer()
                CloseButton(action: onClose)
            }
            .padding(.horizontal, Theme.Spacing.xs)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Continue", action: onClose)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .background(Theme.background.ignoresSafeArea())
        .onAppear { withAnimation(Motion.screen) { shown = true } }
    }
}
