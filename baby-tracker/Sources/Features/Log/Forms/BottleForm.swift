import SwiftUI

/// Breast milk or formula, start time and amount.
struct BottleForm: View {
    @Bindable var draft: LogDraft
    let lastAmountML: Double?
    @Environment(AppModel.self) private var model
    @State private var showsAmount = false

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ChoiceRow<MilkKind>(selection: $draft.milk)
                .padding(.horizontal, Theme.Spacing.xl)
            FormGroup {
                DateRow(label: "Start Time", date: $draft.start)
                ValueRow(label: "Amount", value: draft.amountML.map(model.volumeUnit.format)) { showsAmount = true }
            }
        }
        .sheet(isPresented: $showsAmount) {
            AmountSheet(title: "Amount", initialML: draft.amountML, lastML: lastAmountML) { draft.amountML = $0 }
        }
    }

}
