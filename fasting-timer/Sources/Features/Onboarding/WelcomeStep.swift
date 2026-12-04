import SwiftUI

/// The first screen: Pip waving, the promise, Continue, Restore and the legal links.
struct WelcomeStep: View {
    let title: String
    let subtitle: String
    let onNext: () -> Void

    @Environment(PurchaseStore.self) private var store
    @Environment(\.openURL) private var openURL
    @State private var notice: Notice?

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content.frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .statusBarScrim()
        }
        .noticeAlert($notice)
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: Theme.Spacing.section)
            Mascot(pose: .welcome, size: Theme.Size.heroArt)
            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle)
                    .font(Theme.Typeface.light)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: Theme.Spacing.xl)
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Continue", action: onNext)
                LinkButton(title: store.isWorking ? "Restoring…" : "Have a subscription? Restore", color: Theme.accent, action: restore)
                    .disabled(store.isWorking)
                LegalLinks()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
    }

    private func restore() {
        Task { notice = await store.restore() }
    }
}
