import SwiftUI

/// A number typed in place, with its unit beside it. It reads "Add" while empty. Whole numbers get a pad
/// without a decimal point.
/// The number and its unit share one font and baseline, so they line up with the values of other rows.
struct NumberField: View {
    let label: String
    let unit: String
    @Binding var value: Double?
    let fractionDigits: Int
    /// The second number of a pair, such as ounces after pounds: it reads "0" with its unit while empty.
    var isSecond = false
    @FocusState.Binding var focused: Bool
    @State private var text = ""
    /// The last text written from `value`, so syncing never writes a rounded copy back.
    @State private var synced: String?
    @State private var selection: TextSelection?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            TextField("", text: $text, selection: $selection, prompt: prompt)
                .keyboardType(fractionDigits == 0 ? .numberPad : .decimalPad)
                .focused($focused)
                .fixedSize()
                .multilineTextAlignment(.trailing)
                .font(Theme.Typeface.callout.weight(text.isEmpty ? .medium : .regular).monospacedDigit())
                .foregroundStyle(focused ? Theme.ink : Theme.secondary)
                .tint(Theme.accent)
                .frame(minWidth: focused ? 28 : 0, alignment: .trailing)
                .padding(.horizontal, focused ? Theme.Spacing.xs : 0)
                .padding(.vertical, focused ? Theme.Spacing.xxs : 0)
                .background(focused ? Theme.raised : .clear, in: .rect(cornerRadius: Theme.Radius.field))
                .accessibilityLabel(label)
                .accessibilityValue(text.isEmpty ? "Empty" : "\(text) \(unit)")
            if focused || isSecond || !text.isEmpty {
                Text(unit)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .accessibilityHidden(true)
            }
        }
        .contentShape(.rect)
        .onTapGesture { focused = true }
        .animation(Motion.quick, value: focused)
        .onAppear(perform: sync)
        .onChange(of: value) { _, new in
            if parse(text) != new { sync() }
        }
        .onChange(of: text) { _, new in
            guard new != synced else { return }
            synced = nil
            value = parse(new)
        }
        .onChange(of: focused) { _, isFocused in
            // What was typed takes the form of the value: "007" becomes "7".
            if isFocused { selectAll() } else { sync() }
        }
    }

    private var prompt: Text {
        focused || isSecond ? Text("0").foregroundStyle(Theme.muted) : Text("Add").foregroundStyle(Theme.ink)
    }

    /// Selects the old number when the field gets focus, so the first digit typed replaces it.
    /// Without this the caret can land in front of the old digits and "90" becomes "590".
    private func selectAll() {
        guard !text.isEmpty else { return }
        Task {
            // The tap that gives focus also puts the caret somewhere: select after it.
            try? await Task.sleep(for: .milliseconds(80))
            guard focused, !text.isEmpty else { return }
            selection = TextSelection(range: text.startIndex..<text.endIndex)
        }
    }

    private func sync() {
        let string = value.map { $0.formatted(.number.precision(.fractionLength(0...fractionDigits)).grouping(.never)) } ?? ""
        synced = string
        text = string
    }

    private func parse(_ string: String) -> Double? {
        let separator = Locale.current.decimalSeparator ?? "."
        let normalized = string.replacingOccurrences(of: separator, with: ".").replacingOccurrences(of: ",", with: ".")
        guard let number = Double(normalized), number > 0 else { return nil }
        guard fractionDigits == 0 else { return number }
        return number >= 1 ? number.rounded(.down) : nil
    }
}
