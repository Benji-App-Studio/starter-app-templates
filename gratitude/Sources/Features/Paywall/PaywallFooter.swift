import SwiftUI

/// Restore, Terms and Privacy under the paywall buttons.
struct PaywallFooter: View {
    let restore: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            link("Restore", action: restore)
            link("Terms") { openURL(AppConfig.termsURL) }
            link("Privacy") { openURL(AppConfig.privacyURL) }
        }
        .frame(maxWidth: .infinity)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .fixedSize()
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
