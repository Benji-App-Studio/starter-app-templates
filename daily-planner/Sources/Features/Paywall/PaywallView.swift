import SwiftUI

/// The soft paywall: Free vs Pro, how the trial works, and one yearly offer with a three-day
/// trial up front. "Skip For Now" (or the close button in the sheet) always lets the person past.
struct PaywallView: View {
    let isSheet: Bool
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @State private var showsPlans = false
    @State private var notice: Notice?

    private var yearly: Plan? { store.plans.first { $0.id == .yearly } }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text("\(AppConfig.name) Pro")
                        Image(systemName: "star.fill").font(.title3).accessibilityHidden(true)
                    }
                    .font(Theme.Typeface.title)
                    .foregroundStyle(.tint)
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text("VS")
                            .font(Theme.Typeface.title3)
                            .foregroundStyle(Theme.muted)
                        Text("\(AppConfig.name) Free")
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                    }
                    .padding(.leading, Theme.Spacing.section)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(AppConfig.name) Pro versus \(AppConfig.name) Free")
                .accessibilityAddTraits(.isHeader)
                FeatureTable()
                TrialTimeline()
                VStack(spacing: Theme.Spacing.xs) {
                    Laurel(text: "Private by design · works offline")
                    Laurel(text: "No account · no ads")
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) { bottomBar }
        .overlay(alignment: .topLeading) {
            if isSheet {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                        .frame(width: Theme.Size.target, height: Theme.Size.target)
                        .background(Theme.sunk, in: .circle)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Close")
                .padding(Theme.Spacing.md)
            }
        }
        .sheet(isPresented: $showsPlans) {
            AllPlansSheet { plan in buy(plan) }
        }
        .noticeAlert($notice)
    }

    private var bottomBar: some View {
        VStack(spacing: Theme.Spacing.xs) {
            offerLine
                .font(Theme.Typeface.subheadline)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .redacted(reason: yearly == nil ? .placeholder : [])
            PrimaryButton(title: "Start your free trial", isWorking: store.isWorking) { buy(.yearly) }
                .disabled(yearly == nil || store.isWorking)
            if !isSheet {
                Button(action: onClose) {
                    Text("Skip For Now")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(.tint)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(.tint.opacity(0.12), in: .rect(cornerRadius: Theme.Radius.control))
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
            PaywallLinks(onAllPlans: { showsPlans = true }) {
                Task { notice = await store.restore() }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.md)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet)
                .fill(Theme.surface)
                .shadow(color: .black.opacity(0.08), radius: 16, y: -4)
                .ignoresSafeArea(edges: .bottom)
        }
    }

    /// "Try 3 days for free, then just **$14.99 / year**."
    private var offerLine: Text {
        let days = yearly?.trialDays ?? 3
        let price = yearly?.displayPrice ?? "$14.99"
        return Text("Try \(days) days for free, then just \(Text("\(price) / year").fontWeight(.bold)).")
    }

    private func buy(_ plan: PlanID) {
        Task {
            model.purchasedPlan = plan
            if !isSheet { model.showsProWelcome = true }
            let error = await store.purchase(plan)
            if !model.entitled {
                model.showsProWelcome = false
                model.purchasedPlan = nil
            }
            if let error { notice = Notice(title: "Purchase failed", message: error) }
            // A sheet paywall closes itself once Pro is unlocked, wherever it was opened from.
            if isSheet && model.entitled { onClose() }
        }
    }
}
