import SwiftUI

/// Restore, Terms and Privacy: the compact row under the paywall's button. Each link is a full
/// 44 pt target.
struct PaywallLinks: View {
    @Environment(\.openURL) private var openURL
    let isDisabled: Bool
    let onRestore: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            PaywallLink(title: "Restore", action: onRestore)
                .disabled(isDisabled)
            PaywallLink(title: "Terms", action: openTerms)
            PaywallLink(title: "Privacy", action: openPrivacy)
        }
    }

    private func openTerms() {
        openURL(AppConfig.termsURL)
    }

    private func openPrivacy() {
        openURL(AppConfig.privacyURL)
    }
}
