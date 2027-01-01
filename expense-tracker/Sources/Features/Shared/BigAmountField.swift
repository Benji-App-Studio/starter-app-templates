import SwiftUI

/// The amount someone types, large in the middle, with the currency in front of it.
struct BigAmountField: View {
    let label: String
    @Binding var text: String
    var focus: FocusState<Bool>.Binding
    /// The first run has not saved its currency yet.
    var currency: String?

    @Environment(AppModel.self) private var model
    @ScaledMetric(relativeTo: .largeTitle) private var size = Theme.Size.entryAmount

    private var prompt: String {
        model.decimals ? 0.0.formatted(.number.precision(.fractionLength(2))) : "0"
    }

    var body: some View {
        let points = min(size, 84)
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(Money.symbol(currency ?? model.currency))
                .font(.custom("Cormorant Garamond", fixedSize: points * 0.7).weight(.medium).italic())
                .foregroundStyle(Theme.secondary)
            // A hidden copy of the text sizes the field, so the symbol stands close to whatever is typed.
            Text(text.isEmpty ? prompt : text)
                .font(.custom("Cormorant Garamond", fixedSize: points).weight(.semibold).italic())
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.trailing, 6)
                .hidden()
                .overlay {
                    TextField(label, text: $text, prompt: Text(prompt).foregroundStyle(Theme.muted))
                        .accessibilityLabel(label)
                        .font(.custom("Cormorant Garamond", fixedSize: points).weight(.semibold).italic())
                        .foregroundStyle(Theme.ink)
                        .minimumScaleFactor(0.5)
                        .keyboardType(model.decimals ? .decimalPad : .numberPad)
                        .focused(focus)
                }
        }
        .frame(maxWidth: .infinity, minHeight: points * 1.15)
        .contentShape(.rect)
        .onTapGesture { focus.wrappedValue = true }
        .onChange(of: text) { _, new in
            let clean = Money.cleanInput(new, decimals: model.decimals)
            if clean != new { text = clean }
        }
    }
}
