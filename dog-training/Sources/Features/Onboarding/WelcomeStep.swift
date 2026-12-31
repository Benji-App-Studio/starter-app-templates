import SwiftUI

/// The first words under Biscuit's greeting: the promise, Get started, Restore and the legal links.
struct WelcomeStep: View {
    let title: String
    let subtitle: String
    let onNext: () -> Void

    @Environment(PurchaseStore.self) private var store
    @State private var notice: Notice?

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                    .comesIn(0, wait: 0.5)
                Text(subtitle)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .comesIn(1, wait: 0.5)
            }
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            SceneFootBar {
                PrimaryButton(title: "Get started", showsChevron: true, action: onNext)
                LinkButton(title: store.isRestoring ? "Restoring…" : "I have a subscription", color: Theme.accent, action: restore)
                    .disabled(store.isWorking)
                LegalLinks()
            }
        }
        .noticeAlert($notice)
    }

    private func restore() {
        Task { notice = await store.restore() }
    }
}
