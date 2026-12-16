import SwiftUI

/// Step 15: how the free trial works, before the plans. Continue opens the paywall.
struct TrialStep: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store

    private var trialDays: Int {
        store.plans.compactMap(\.trialDays).first ?? PaywallConfig.plans.compactMap(\.trialDays).first ?? 7
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Text("How your free \(trialDays)-day trial works")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)

                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(Array(PaywallConfig.timeline.enumerated()), id: \.offset) { index, milestone in
                        VStack(spacing: Theme.Spacing.xs) {
                            // Today is filled: it is the step you are on. The later ones are outlines.
                            Image(systemName: milestone.symbol)
                                .font(.body.weight(.semibold))
                                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                                .foregroundStyle(index == 0 ? Theme.onAccent : Theme.accent)
                                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                                .background(index == 0 ? Theme.accent : Theme.accentSoft, in: .circle)
                                .padding(.bottom, Theme.Spacing.xxs)
                                .accessibilityHidden(true)
                            Text(milestone.title)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Text(milestone.detail)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .multilineTextAlignment(.center)
                        .padding(.vertical, Theme.Spacing.lg)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(maxWidth: .infinity)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.lg)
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
