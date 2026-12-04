import SwiftUI

/// "You have chosen": the plan, the total and how it bills, then the purchase.
struct PlanConfirmSheet: View {
    let plan: Plan

    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var notice: Notice?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            HStack {
                Text("You have chosen")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                Spacer()
                CloseButton { dismiss() }
            }
            VStack(spacing: Theme.Spacing.sm) {
                row(plan.title, plan.displayPrice)
                Divider()
                row("Per week", plan.displayPricePerWeek)
                row("Total today", plan.displayPrice, bold: true)
            }
            .card()
            Text("\(plan.billingLine). \(PaywallConfig.footnote)")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            PrimaryButton(title: "Subscribe", isLoading: store.isWorking, action: buy)
        }
        .padding(Theme.Spacing.gutter)
        .background(Theme.background)
        .presentationDetents([.medium])
        .noticeAlert($notice)
    }

    private func row(_ title: String, _ value: String, bold: Bool = false) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                Text(title)
                Spacer()
                Text(value)
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                Text(value)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(bold ? Theme.Typeface.headline : Theme.Typeface.callout)
        .foregroundStyle(Theme.ink)
    }

    private func buy() {
        Task {
            if let message = await store.purchase(plan.id) {
                notice = Notice(title: "Purchase failed", message: message)
            } else {
                dismiss()
            }
        }
    }
}
