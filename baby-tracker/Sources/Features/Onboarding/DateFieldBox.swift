import SwiftUI

/// "Birthdate  Jan 20, 2026" in a field box. Tapping opens an inline wheel under the label and the
/// value turns into Done; Done folds it away again.
struct DateFieldBox: View {
    let label: String
    @Binding var date: Date
    let range: ClosedRange<Date>
    @State private var isOpen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        FieldBox {
            VStack(spacing: 0) {
                Button(action: toggle) {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: Theme.Spacing.sm) {
                            labelText
                            Spacer(minLength: Theme.Spacing.xs)
                            valueText
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            labelText
                            valueText
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(label)
                .accessibilityValue(date.formatted(date: .long, time: .omitted))
                .accessibilityHint(isOpen ? "Closes the date picker" : "Opens the date picker")
                if isOpen {
                    DatePicker(label, selection: $date, in: range, displayedComponents: .date)
                        .datePickerStyle(.wheel)
                        .labelsHidden()
                        .frame(maxWidth: .infinity)
                        .transition(Motion.rowTransition(reduceMotion: reduceMotion))
                }
            }
        }
        .clipped()
        .sensoryFeedback(.selection, trigger: isOpen)
    }

    private var labelText: some View {
        Text(label)
            .font(Theme.Typeface.rowLabel)
            .foregroundStyle(Theme.ink)
    }

    @ViewBuilder private var valueText: some View {
        if isOpen {
            Text("Done")
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.accent)
        } else {
            Text(date, format: .dateTime.month(.abbreviated).day().year())
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.ink)
        }
    }

    private func toggle() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        withAnimation(Motion.card) { isOpen.toggle() }
    }
}
