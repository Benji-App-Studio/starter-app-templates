import SwiftUI

/// A row that takes a number in place: "Add" while empty, "8.8 kg" once set. Tapping the row brings up the
/// decimal pad; the log sheet's keyboard bar adds Done (and the fl oz / mL switch, for amounts). The number and its unit share one font
/// and baseline, so "Add" and "kg" line up with every other value in the ledger.
struct InlineNumberRow: View {
    let label: String
    let unit: String
    @Binding var value: Double?
    var fractionDigits = 2
    /// True for amounts: the keyboard bar offers fl oz / mL while this row is focused.
    var switchesVolumeUnit = false
    @Environment(KeypadModel.self) private var keypad: KeypadModel?
    @FocusState private var focused: Bool
    @State private var text = ""
    /// The last text written from `value`, so syncing never writes a rounded copy back.
    @State private var synced: String?
    @State private var selection: TextSelection?

    var body: some View {
        FormRow(label: label) {
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                TextField("", text: $text, selection: $selection, prompt: focused ? nil : Text("Add").foregroundStyle(Theme.ink))
                    .keyboardType(.decimalPad)
                    .focused($focused)
                    .fixedSize()
                    .multilineTextAlignment(.trailing)
                    .font(Theme.Typeface.callout.weight(text.isEmpty ? .medium : .regular).monospacedDigit())
                    .foregroundStyle(focused ? Theme.onAccent : Theme.secondary)
                    .tint(Theme.onAccent)
                    .frame(minWidth: focused ? 28 : 0, alignment: .trailing)
                    .padding(.horizontal, focused ? Theme.Spacing.xxs : 0)
                    .padding(.vertical, focused ? 2 : 0)
                    .background(focused ? Theme.accent : .clear, in: .rect(cornerRadius: 4))
                    .accessibilityLabel(label)
                    .accessibilityValue(text.isEmpty ? "Empty" : "\(text) \(unit)")
                if focused || !text.isEmpty {
                    Text(unit)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .accessibilityHidden(true)
                }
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
            keypad?.showsVolumeUnit = isFocused && switchesVolumeUnit
            if isFocused { selectAll() }
        }
    }

    /// Selects the old number when the row gets focus, so the first digit typed replaces it.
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
        return number
    }
}
