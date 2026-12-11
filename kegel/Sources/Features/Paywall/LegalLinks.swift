import SwiftUI

/// Terms, Privacy and Restore under every paywall: in a row, or stacked when the text is large.
struct LegalLinks: View {
    let onRestore: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.lg) { links }
            VStack(spacing: 0) { links }
        }
        .font(Theme.Typeface.small.weight(.semibold))
        .foregroundStyle(Theme.muted)
        .buttonStyle(PressStyle())
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var links: some View {
        Group {
            Button("Terms of Use") { openURL(AppConfig.termsURL) }
            Button("Privacy Policy") { openURL(AppConfig.privacyURL) }
            Button("Restore", action: onRestore)
        }
        .lineLimit(1)
        .fixedSize()
        .frame(minHeight: Theme.Size.tapTarget)
    }
}
