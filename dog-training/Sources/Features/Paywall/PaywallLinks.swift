import SwiftUI

/// Restore · Terms · Privacy under every purchase button.
struct PaywallLinks: View {
    @Binding var notice: Notice?

    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            LinkButton(title: store.isRestoring ? "Restoring…" : "Restore") {
                Task { notice = await store.restore() }
            }
            .disabled(store.isWorking)
            Text("·").foregroundStyle(Theme.muted)
            LinkButton(title: "Terms") { openURL(AppConfig.termsURL) }
            Text("·").foregroundStyle(Theme.muted)
            LinkButton(title: "Privacy") { openURL(AppConfig.privacyURL) }
        }
        .font(Theme.Typeface.caption)
    }
}
