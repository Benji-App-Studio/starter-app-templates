import SwiftUI

/// "Start Time   Today 3:00 PM". Tapping opens the wheels inline under the row and the value turns into
/// "Done"; an unset time reads "Add".
struct LogDateRow: View {
    let label: String
    @Binding var date: Date
    var components: DatePickerComponents = [.date, .hourAndMinute]
    var range: ClosedRange<Date> = Date.distantPast...Date.now.addingTimeInterval(86_400 * 366)
    var isSet = true
    @State private var isOpen = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var value: String {
        guard isSet else { return "Add" }
        return components.contains(.hourAndMinute) ? Format.dayTime(date) : Format.day(date)
    }

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(Motion.card) { isOpen.toggle() }
            } label: {
                FormRow(label: label) {
                    Text(isOpen ? "Done" : value)
                        .font(Theme.Typeface.callout.weight(isOpen || !isSet ? .medium : .regular))
                        .foregroundStyle(isOpen || !isSet ? Theme.ink : Theme.secondary)
                        .monospacedDigit()
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .accessibilityValue(value)
            .accessibilityHint(isOpen ? "Closes the time wheels" : "Opens the time wheels")
            if isOpen {
                DatePicker(label, selection: $date, in: range, displayedComponents: components)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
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
