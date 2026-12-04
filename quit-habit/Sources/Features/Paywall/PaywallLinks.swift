import SwiftUI

/// Restore purchases · Terms · Privacy.
struct PaywallLinks: View {
    @Environment(PurchaseStore.self) private var store
    let onRestore: () -> Void
    let onTerms: () -> Void
    let onPrivacy: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.lg) { links }
            VStack(spacing: Theme.Spacing.xxs) { links }
        }
        .font(Theme.Typeface.caption)
        .foregroundStyle(Theme.secondary)
        .buttonStyle(PressStyle())
    }

    @ViewBuilder private var links: some View {
        Button("Restore purchases", action: onRestore)
            .frame(minHeight: Theme.Size.tapTarget)
            .disabled(store.isWorking)
        Button("Terms", action: onTerms)
            .frame(minHeight: Theme.Size.tapTarget)
        Button("Privacy", action: onPrivacy)
            .frame(minHeight: Theme.Size.tapTarget)
    }
}
