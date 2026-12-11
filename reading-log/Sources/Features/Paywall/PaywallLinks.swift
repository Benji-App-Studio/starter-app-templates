import SwiftUI

/// Restore, Privacy and Terms under every paywall button. When the three full labels do not fit
/// on one line, shorter ones are used instead of cutting a label off.
struct PaywallLinks: View {
    @Binding var notice: Notice?
    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL

    var body: some View {
        ViewThatFits(in: .horizontal) {
            row(restore: "Restore Purchases", privacy: "Privacy policy", terms: "Terms of Use")
            row(restore: "Restore", privacy: "Privacy", terms: "Terms")
        }
        .disabled(store.isWorking)
    }

    private func row(restore: String, privacy: String, terms: String) -> some View {
        HStack(spacing: Theme.Spacing.lg) {
            link(restore, label: "Restore Purchases") { Task { notice = await store.restore() } }
            link(privacy, label: "Privacy policy") { openURL(AppConfig.privacyURL) }
            link(terms, label: "Terms of Use") { openURL(AppConfig.termsURL) }
        }
    }

    private func link(_ title: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.muted)
                .fixedSize()
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
