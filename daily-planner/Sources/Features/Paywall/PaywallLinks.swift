import SwiftUI

/// All Plans · Restore · Terms · Privacy under the button.
struct PaywallLinks: View {
    let onAllPlans: () -> Void
    let onRestore: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Button("All Plans", action: onAllPlans)
            Button("Restore", action: onRestore)
            Button("Terms") { openURL(AppConfig.termsURL) }
            Button("Privacy") { openURL(AppConfig.privacyURL) }
        }
        .font(Theme.Typeface.caption.weight(.medium))
        .foregroundStyle(Theme.secondary)
        .frame(minHeight: Theme.Size.target)
        .buttonStyle(PressStyle())
    }
}
