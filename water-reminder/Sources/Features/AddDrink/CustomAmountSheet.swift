import SwiftUI

/// The keypad for an exact amount: "100 ml / Custom amount" and "+ GREEN TEA".
struct CustomAmountSheet: View {
    let beverage: Beverage
    let unit: VolumeUnit
    let onAdd: (Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @FocusState private var focused: Bool

    private var value: Int? { Int(text).flatMap { $0 > 0 ? $0 : nil } }
    private var amountMl: Int? { value.map { Volume.ml(from: $0, in: unit) }.flatMap { $0 <= 5000 ? $0 : nil } }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack {
                Spacer()
                CloseButton { dismiss() }
            }
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                TextField("0", text: $text)
                    .keyboardType(.numberPad)
                    .focused($focused)
                    .font(Theme.Typeface.numeralHero)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .fixedSize()
                    .onChange(of: text) { _, new in text = String(new.filter(\.isNumber).prefix(4)) }
                Text(unit.symbol)
                    .font(Theme.Typeface.numeralHero)
                    .foregroundStyle(Theme.ink)
            }
            .foregroundStyle(Theme.ink)
            Text("Custom amount")
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.secondary)
            PillButton(title: "+ \(beverage.name.uppercased())", tint: Color(light: beverage.hex, dark: beverage.hex),
                       foreground: .white, isEnabled: amountMl != nil) {
                guard let amountMl else { return }
                dismiss()
                onAdd(amountMl)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .background(Theme.background)
        .onAppear { focused = true }
    }
}
