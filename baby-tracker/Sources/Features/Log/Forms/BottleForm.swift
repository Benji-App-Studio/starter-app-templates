import SwiftUI

/// The amount in the bottle, which milk, when, and the same amount typed in for an exact number.
struct BottleForm: View {
    @Bindable var draft: LogDraft
    let lastAmountML: Double?

    private var milk: MilkKind? { draft.milk.flatMap(MilkKind.init) }

    var body: some View {
        FormGroup {
            BottleDial(millilitres: $draft.amountML, milk: milk)
                .formBlock()
            if draft.amountML == nil, let lastAmountML {
                UseLastAmountRow(millilitres: lastAmountML) { draft.amountML = lastAmountML }
                    .transition(Unfold())
            }
            AmountRow(label: "Exact amount", millilitres: $draft.amountML)
            ChoiceRow<MilkKind>(selection: $draft.milk)
                .formBlock()
            LogDateRow(label: "Start time", date: $draft.start)
        }
        .animation(Motion.card, value: draft.amountML == nil)
    }
}
