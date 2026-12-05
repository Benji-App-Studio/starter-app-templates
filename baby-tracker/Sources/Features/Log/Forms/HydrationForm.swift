import SwiftUI

/// A drink: time and amount, with quick sizes.
struct HydrationForm: View {
    @Bindable var draft: LogDraft
    let lastAmountML: Double?
    @Environment(AppModel.self) private var model
    @State private var showsAmount = false

    private let quick: [Double] = [250, 350, 500]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ArtIcon(name: "icon-hydration", size: 88)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(quick, id: \.self) { ml in
                    Chip(title: model.volumeUnit.format(ml), isOn: draft.amountML == ml) { draft.amountML = ml }
                }
            }
            .sensoryFeedback(.selection, trigger: draft.amountML)
            FormGroup {
                DateRow(label: "Time", date: $draft.start)
                ValueRow(label: "Amount", value: draft.amountML.map(model.volumeUnit.format)) { showsAmount = true }
            }
        }
        .sheet(isPresented: $showsAmount) {
            AmountSheet(title: "Amount", initialML: draft.amountML, lastML: lastAmountML) { draft.amountML = $0 }
        }
    }
}
