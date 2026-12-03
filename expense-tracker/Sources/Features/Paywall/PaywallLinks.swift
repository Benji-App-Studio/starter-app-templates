import SwiftUI

/// Restore · Terms · Privacy, small and quiet under the button.
struct PaywallLinks: View {
    let restore: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Button("Restore", action: restore)
            Text("·").accessibilityHidden(true)
            Button("Terms") { openURL(AppConfig.termsURL) }
            Text("·").accessibilityHidden(true)
            Button("Privacy") { openURL(AppConfig.privacyURL) }
        }
        .font(Theme.Typeface.footnote)
        .foregroundStyle(Theme.secondary)
        .buttonStyle(PressStyle())
        .frame(minHeight: Theme.Size.hit)
    }
}
