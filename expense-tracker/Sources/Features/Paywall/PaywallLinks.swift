import SwiftUI

/// Restore, Terms and Privacy under the paywall button. Each word is a full 44 pt target; at the
/// largest text sizes the row stacks instead of clipping.
struct PaywallLinks: View {
    let onRestore: () -> Void

    @Environment(\.openURL) private var openURL

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.xs) { links }
            VStack(spacing: 0) { links }
        }
        .font(Theme.Typeface.caption.weight(.medium))
        .foregroundStyle(Theme.secondary)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
    }

    @ViewBuilder private var links: some View {
        PaywallLink(title: "Restore", action: onRestore)
        PaywallLink(title: "Terms") { openURL(AppConfig.termsURL) }
        PaywallLink(title: "Privacy") { openURL(AppConfig.privacyURL) }
    }
}
