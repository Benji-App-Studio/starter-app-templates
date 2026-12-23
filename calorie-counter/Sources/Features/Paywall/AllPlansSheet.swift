import SwiftUI

/// "Choose a plan": every plan except the wheel's offer.
struct AllPlansSheet: View {
    @Environment(PurchaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Binding var selection: PlanID
    @Binding var notice: Notice?
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                Text("Choose a plan")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .padding(.bottom, Theme.Spacing.xs)
                ForEach(store.plans.filter { $0.id != .offer }) { plan in
                    PlanCard(plan: plan, config: PaywallConfig.config(plan.id), isSelected: selection == plan.id) {
                        selection = plan.id
                    }
                }
                Button("Go back") { dismiss() }
                    .font(Theme.Typeface.callout)
                    .underline()
                    .foregroundStyle(Theme.muted)
                    .frame(minHeight: Theme.Size.target)
                PaywallLinks(notice: $notice)
            }
            .padding(Theme.Spacing.gutter)
        }
        .safeAreaInset(edge: .bottom) {
            Button(store.isWorking ? "Purchasing…" : "Continue") {
                dismiss()
                onContinue()
            }
            .buttonStyle(.primary)
            .disabled(store.isWorking)
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .presentationDetents([.fraction(0.64), .large])
        .presentationCornerRadius(Theme.Radius.panel)
    }
}
