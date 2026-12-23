import SwiftUI

/// "Restore purchases" in accent, then the underlined Terms of Service - Privacy Policy.
struct PaywallLinks: View {
    @Environment(PurchaseStore.self) private var store
    let onRestore: () -> Void
    let onTerms: () -> Void
    let onPrivacy: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button("Restore purchases", action: onRestore)
                .font(Theme.Typeface.small)
                .foregroundStyle(Theme.accentInk)
                .frame(minHeight: Theme.Size.tapTarget)
                .disabled(store.isWorking)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    legal("Terms of Service", action: onTerms)
                    Text("-").accessibilityHidden(true)
                    legal("Privacy Policy", action: onPrivacy)
                }
                VStack(spacing: 0) {
                    legal("Terms of Service", action: onTerms)
                    legal("Privacy Policy", action: onPrivacy)
                }
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity)
        .buttonStyle(PressStyle())
    }

    private func legal(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).underline()
        }
        .frame(minHeight: Theme.Size.tapTarget)
    }
}
