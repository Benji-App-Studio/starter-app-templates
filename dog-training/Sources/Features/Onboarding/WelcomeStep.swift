import SwiftUI

/// The first screen: Biscuit, the promise, Get started, Restore and the legal links.
struct WelcomeStep: View {
    let title: String
    let subtitle: String
    let onNext: () -> Void

    @Environment(PurchaseStore.self) private var store
    @State private var notice: Notice?

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                content.frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .statusBarScrim()
        }
        .background { BoneBackdrop() }
        .noticeAlert($notice)
    }

    private var content: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer(minLength: Theme.Spacing.section)
            Mascot(pose: .welcome, size: Theme.Size.heroArt)
                .modifier(BreathingEffect())
            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.gutter)
            Spacer(minLength: Theme.Spacing.xl)
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Get started", showsChevron: true, action: onNext)
                PrimaryButton(title: store.isRestoring ? "Restoring…" : "I have a subscription",
                              fill: Theme.surface, ink: Theme.ink, action: restore)
                    .overlay { Capsule().strokeBorder(Theme.outline).allowsHitTesting(false) }
                    .disabled(store.isWorking)
                    .padding(.top, Theme.Spacing.xs)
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
