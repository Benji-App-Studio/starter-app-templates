import SwiftUI

/// "Restore purchase | Terms of use | Privacy" under the paywall button.
struct PaywallLinks: View {
    let onRestore: () -> Void
    let onTerms: () -> Void
    let onPrivacy: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button("Restore purchase", action: onRestore)
            Text("|").foregroundStyle(Theme.hairline).accessibilityHidden(true)
            Button("Terms of use", action: onTerms)
            Text("|").foregroundStyle(Theme.hairline).accessibilityHidden(true)
            Button("Privacy", action: onPrivacy)
        }
        .font(Theme.Typeface.small)
        .foregroundStyle(Theme.muted)
        .frame(minHeight: Theme.Size.tapTarget)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
