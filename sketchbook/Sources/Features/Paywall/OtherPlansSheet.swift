import SwiftUI

/// Pro next to Free, with a weekly or yearly switch. Free closes the paywall and keeps the free tier.
struct OtherPlansSheet: View {
    let freeAccess: Bool
    let onPurchase: (PlanID, Bool) -> Void
    let onContinueFree: () -> Void
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var period: PlanID = .yearly

    private var plan: Plan? { store.plans.first { $0.id == period } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Picker("Billing", selection: $period) {
                    Text("Weekly").tag(PlanID.weekly)
                    Text("Yearly").tag(PlanID.yearly)
                }
                .pickerStyle(.segmented)

                planBox(
                    title: "Pro",
                    price: plan.map { "\($0.displayPrice)/\($0.period)" } ?? "",
                    note: plan?.id == .yearly ? plan.map { "\($0.displayPricePerWeek) a week" } : nil,
                    features: PaywallConfig.benefits.map(\.text),
                    isHighlighted: true
                ) {
                    PrimaryButton(title: freeAccess && plan?.trialDays != nil ? "Try Pro for free" : "Get Pro", isLoading: store.isWorking, isEnabled: plan != nil) {
                        onPurchase(period, freeAccess)
                    }
                }

                planBox(
                    title: "Free",
                    price: Decimal.zero.formatted(.currency(code: plan?.currencyCode ?? "USD")),
                    note: nil,
                    features: [
                        "\(FreeTier.journalLimit) journals, plus Start Here",
                        "Pencil, fountain pen, marker, felt tip and eraser",
                        "A new drawing prompt every day",
                        "\(FreeTier.workbookIDs.count) workbooks",
                        "Share pages as images and journals as PDFs",
                    ],
                    isHighlighted: false
                ) {
                    Button(action: onContinueFree) {
                        Text("Continue with Free")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.Size.primaryButton)
                            .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .safeAreaInset(edge: .top) {
            SheetHeader(title: "Other plans") { dismiss() }
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
        }
        .background(Theme.background)
        .sensoryFeedback(.selection, trigger: period)
        .presentationDragIndicator(.visible)
    }

    private func planBox(
        title: String,
        price: String,
        note: String?,
        features: [String],
        isHighlighted: Bool,
        @ViewBuilder action: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(price)
                        .font(Theme.Typeface.headline)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    if let note {
                        Text(note)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                ForEach(features, id: \.self) { feature in
                    Label(feature, systemImage: "checkmark")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                }
            }
            action()
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(isHighlighted ? Theme.accent : Theme.hairline, lineWidth: isHighlighted ? 2 : 1)
        }
        .animation(Motion.quick, value: period)
    }
}
