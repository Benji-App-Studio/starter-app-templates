import SwiftUI

/// A drink: time and amount, typed in place, with the last amount one tap away.
struct HydrationForm: View {
    @Bindable var draft: LogDraft
    let lastAmountML: Double?

    var body: some View {
        FormGroup {
            LogDateRow(label: "Time", date: $draft.start)
            AmountRow(millilitres: $draft.amountML)
            if draft.amountML == nil, let lastAmountML {
                UseLastAmountRow(millilitres: lastAmountML) { draft.amountML = lastAmountML }
            }
        }
        .animation(Motion.card, value: draft.amountML == nil)
    }
}
