import SwiftUI

/// A serif row with its value on the right that opens an inline wheel under itself. While open the value
/// reads "Done"; only one row in an editor is open at a time, keyed by `id`.
struct ReminderPickerRow<Picker: View>: View {
    let label: String
    let value: String
    let id: String
    @Binding var open: String?
    @ViewBuilder let picker: Picker
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isOpen: Bool { open == id }

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(Motion.card) { open = isOpen ? nil : id }
            } label: {
                HStack(spacing: Theme.Spacing.sm) {
                    Text(label)
                        .font(Theme.Typeface.rowLabel)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: Theme.Spacing.xs)
                    Text(isOpen ? "Done" : value)
                        .font(Theme.Typeface.callout.weight(isOpen ? .medium : .regular))
                        .foregroundStyle(isOpen ? Theme.ink : Theme.secondary)
                        .monospacedDigit()
                        .contentTransition(.opacity)
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(minHeight: Theme.Size.row)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityValue(value)
            .accessibilityHint(isOpen ? "Closes the picker" : "Opens a picker")
            if isOpen {
                picker
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.bottom, Theme.Spacing.xs)
                    .transition(Motion.rowTransition(reduceMotion: reduceMotion))
            }
        }
        .clipped()
        .sensoryFeedback(.selection, trigger: isOpen)
    }
}
