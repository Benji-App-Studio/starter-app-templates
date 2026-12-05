import SwiftUI

/// Restore, Privacy and Terms under every paywall button.
struct PaywallLinks: View {
    @Binding var notice: Notice?
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            link("Restore Purchases") { Task { notice = await store.restore() } }
            link("Privacy policy") { openURL(AppConfig.privacyURL) }
            link("Terms of Use") { openURL(AppConfig.termsURL) }
        }
        .disabled(store.isWorking)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
