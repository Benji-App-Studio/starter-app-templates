import SwiftUI

/// Terms, Privacy and Restore under every paywall.
struct LegalLinks: View {
    let onRestore: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(spacing: Theme.Spacing.lg) {
            Button("Terms of Use") { openURL(AppConfig.termsURL) }
            Button("Privacy Policy") { openURL(AppConfig.privacyURL) }
            Button("Restore", action: onRestore)
        }
        .font(Theme.Typeface.small.weight(.semibold))
        .foregroundStyle(Theme.muted)
        .buttonStyle(PressStyle())
        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
    }
}
