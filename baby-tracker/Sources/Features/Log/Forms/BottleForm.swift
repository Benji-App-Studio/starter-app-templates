import SwiftUI

/// Breast milk or formula, start time and the amount typed in place.
struct BottleForm: View {
    @Bindable var draft: LogDraft
    let lastAmountML: Double?

    private var amountLabel: String {
        switch draft.milk.flatMap(MilkKind.init) {
        case .breastMilk: "Breast Milk Amount"
        case .formula: "Formula Amount"
        case nil: "Amount"
        }
    }

    var body: some View {
        FormGroup {
            HStack(spacing: Theme.Spacing.lg) {
                ForEach(MilkKind.allCases) { kind in
                    WordCircle(title: kind.title, isOn: draft.milk == kind.rawValue) {
                        draft.milk = draft.milk == kind.rawValue ? nil : kind.rawValue
                    }
                }
            }
            .ledgerSection(vertical: Theme.Spacing.section)
            .sensoryFeedback(.selection, trigger: draft.milk)

            LogDateRow(label: "Start Time", date: $draft.start)
            AmountRow(label: amountLabel, millilitres: $draft.amountML)
            if draft.amountML == nil, let lastAmountML {
                UseLastAmountRow(millilitres: lastAmountML) { draft.amountML = lastAmountML }
            }
        }
        .animation(Motion.card, value: draft.amountML == nil)
    }
}
