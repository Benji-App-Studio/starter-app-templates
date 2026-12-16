import SwiftUI

/// The sheet behind Add on the habit page: the amount typed so far in the habit's color with its
/// unit, over a keypad on the habit's tint. AC clears, ⌫ deletes, the tall ✓ adds the amount.
struct AmountKeypad: View {
    let habit: Habit
    let add: (Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var digits = ""

    /// Amounts stop at six digits; nobody logs a million glasses.
    private let maxDigits = 6
    private var amount: Int { Int(digits) ?? 0 }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                Text(amount, format: .number)
                    .font(Theme.Typeface.numeral)
                    .monospacedDigit()
                    .foregroundStyle(habit.color.solid)
                    .contentTransition(.numericText(value: Double(amount)))
                    .animation(Motion.quick, value: amount)
                if !habit.unit.isEmpty {
                    Text(habit.unit)
                        .font(Theme.Typeface.bodyStrong)
                        .foregroundStyle(Theme.muted)
                }
            }
            .frame(maxWidth: .infinity, minHeight: Theme.Size.keypadDisplay)
            .background(Theme.surface)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Amount to add")

            HStack(spacing: Theme.Spacing.sm) {
                Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
                    GridRow { digit("1"); digit("2"); digit("3") }
                    GridRow { digit("4"); digit("5"); digit("6") }
                    GridRow { digit("7"); digit("8"); digit("9") }
                    GridRow {
                        digit("0").gridCellColumns(2)
                        digit("00")
                    }
                }
                VStack(spacing: Theme.Spacing.sm) {
                    key(label: Text("AC"), accessibility: "Clear") { digits = "" }
                    key(label: Image(systemName: "delete.left"), accessibility: "Delete") {
                        if !digits.isEmpty { digits.removeLast() }
                    }
                    confirm
                }
                .frame(width: Theme.Size.keypadSide)
            }
            .padding(Theme.Spacing.md)
            .frame(maxHeight: .infinity, alignment: .top)
            .background(habit.color.tint)
        }
        .presentationDetents([.height(Theme.Size.keypadSheet)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Theme.Radius.card)
        .sensoryFeedback(.selection, trigger: digits)
    }

    private func digit(_ value: String) -> some View {
        key(label: Text(value), accessibility: value) {
            guard digits.count + value.count <= maxDigits, !(digits.isEmpty && value.hasPrefix("0")) else { return }
            digits += value
        }
    }

    private func key(label: some View, accessibility: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            label
                .font(Theme.Typeface.keypad)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.keypadKey)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(accessibility)
    }

    /// The tall key spanning the last two rows on the right.
    private var confirm: some View {
        Button {
            if amount > 0 { add(amount) }
            dismiss()
        } label: {
            Image(systemName: "checkmark")
                .font(Theme.Typeface.keypad.weight(.bold))
                .foregroundStyle(amount > 0 ? Theme.onAccent : habit.color.solid)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(amount > 0 ? habit.color.solid : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                .animation(Motion.quick, value: amount > 0)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(amount > 0 ? "Add \(amount)" : "Close")
    }
}
