import SwiftUI

/// A number with its name on the left and its unit on the right, one row of a card.
struct NumberField<Field: Hashable>: View {
    let title: String
    let unit: String
    @Binding var text: String
    let field: Field
    var focus: FocusState<Field?>.Binding
    var allowsDecimals = false
    /// The name for VoiceOver, for a field that shows none.
    var spoken: String?
    @State private var selection: TextSelection?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.strong)
                .foregroundStyle(Theme.ink)
                .accessibilityHidden(true)
            TextField("0", text: $text, selection: $selection)
                .keyboardType(allowsDecimals ? .decimalPad : .numberPad)
                .font(Theme.Typeface.number)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.trailing)
                .focused(focus, equals: field)
                .onChange(of: text) { _, typed in if typed.count > 6 { text = String(typed.prefix(6)) } }
                .accessibilityLabel(spoken ?? "\(title), \(unit)")
            Text(unit)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .frame(minWidth: 36, alignment: .leading)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: 60)
        .contentShape(.rect)
        .onTapGesture { focus.wrappedValue = field }
        .onChange(of: focus.wrappedValue == field) { _, isFocused in
            guard isFocused, !text.isEmpty else { return }
            // After the tap has set its own cursor: a new number takes the place of the old one.
            Task {
                try? await Task.sleep(for: .seconds(0.08))
                selection = TextSelection(range: text.startIndex..<text.endIndex)
            }
        }
    }
}
