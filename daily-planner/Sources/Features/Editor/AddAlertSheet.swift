import SwiftUI

/// A custom "X before the task starts" alert. Pro.
struct AddAlertSheet: View {
    let onAdd: (TaskAlert) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var hours = 0
    @State private var minutes = 30

    private var total: Int { max(hours * 60 + minutes, 1) }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Text("\(DurationText.long(total)) before the task starts")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .animation(Motion.quick, value: total)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach([1, 15, 30], id: \.self) { value in
                    ChoiceChip(title: "\(value)m", isSelected: hours == 0 && minutes == value) {
                        hours = 0
                        minutes = value
                    }
                }
            }
            HStack(spacing: 0) {
                Picker("Hours", selection: $hours) {
                    ForEach(0..<24) { Text("\($0) hr").tag($0) }
                }
                Picker("Minutes", selection: $minutes) {
                    ForEach(0..<60) { Text("\($0) min").tag($0) }
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 160)
            PrimaryButton(title: "Add Alert") {
                onAdd(.before(minutes: total))
                dismiss()
            }
        }
        .padding(Theme.Spacing.gutter)
        .presentationDetents([.height(440)])
        .sensoryFeedback(.selection, trigger: total)
    }
}
