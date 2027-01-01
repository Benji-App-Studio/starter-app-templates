import SwiftUI

/// A small field for an amount at the end of a row.
struct AmountField: View {
    let label: String
    @Binding var text: String
    var focus: FocusState<Bool>.Binding?
    @Environment(AppModel.self) private var model

    var body: some View {
        HStack(spacing: 2) {
            Text(Money.symbol(model.currency))
                .foregroundStyle(Theme.secondary)
            field
                .keyboardType(model.decimals ? .decimalPad : .numberPad)
                .multilineTextAlignment(.trailing)
                .fixedSize()
                .frame(minWidth: 44, alignment: .trailing)
                .accessibilityLabel(label)
        }
        .font(Theme.Typeface.amount)
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, Theme.Spacing.sm)
        .frame(minHeight: 40)
        .background(Theme.fill, in: .rect(cornerRadius: Theme.Radius.field, style: .continuous))
        .onChange(of: text) { _, new in
            let clean = Money.cleanInput(new, decimals: model.decimals)
            if clean != new { text = clean }
        }
    }

    @ViewBuilder private var field: some View {
        if let focus {
            TextField(label, text: $text, prompt: Text("0")).focused(focus)
        } else {
            TextField(label, text: $text, prompt: Text("0"))
        }
    }
}
