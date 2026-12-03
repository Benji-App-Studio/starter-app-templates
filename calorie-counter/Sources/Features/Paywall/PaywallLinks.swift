import SwiftUI

/// "Cancel at any time", then Restore | Terms | Privacy as small underlined links.
struct PaywallLinks: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Binding var notice: Notice?

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text("Cancel at any time")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
            HStack(spacing: Theme.Spacing.sm) {
                Button(store.isRestoring ? "Restoring…" : "Restore purchase") {
                    Task { notice = await store.restore() }
                }
                .disabled(store.isWorking)
                Text("|").accessibilityHidden(true)
                Button("Terms") { openURL(AppConfig.termsURL) }
                Text("|").accessibilityHidden(true)
                Button("Privacy") { openURL(AppConfig.privacyURL) }
            }
            .font(Theme.Typeface.footnote)
            .underline()
            .foregroundStyle(Theme.muted)
            .frame(minHeight: Theme.Size.target)
        }
    }
}
