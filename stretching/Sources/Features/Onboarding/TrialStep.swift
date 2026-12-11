import SwiftUI

/// Step 15: how the free trial works, before the plans. Continue opens the paywall.
struct TrialStep: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    private var trialDays: Int {
        store.plans.compactMap(\.trialDays).first ?? PaywallConfig.plans.compactMap(\.trialDays).first ?? 7
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                if !typeSize.isAccessibilitySize {
                    PoseArt(art: "noa-cheer")
                        .frame(height: 180)
                }
                Text("How your free \(trialDays)-day trial works")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)

                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(PaywallConfig.timeline.enumerated()), id: \.offset) { index, milestone in
                        HStack(alignment: .top, spacing: Theme.Spacing.md) {
                            VStack(spacing: 0) {
                                Image(systemName: milestone.symbol)
                                    .font(.body.weight(.semibold))
                                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                                    .foregroundStyle(Theme.onAccent)
                                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                                    .background(Theme.accent, in: .circle)
                                if index < PaywallConfig.timeline.count - 1 {
                                    Rectangle()
                                        .fill(Theme.accent.opacity(0.3))
                                        .frame(width: 3)
                                        .frame(minHeight: Theme.Spacing.xl)
                                }
                            }
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(milestone.title)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                Text(milestone.detail)
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(.bottom, Theme.Spacing.lg)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Continue") { model.chatDone = true }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
        }
    }
}
