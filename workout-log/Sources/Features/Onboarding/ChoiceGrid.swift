import SwiftUI

/// A question's options as chips: two columns for worded answers, one row for numbers.
struct ChoiceGrid: View {
    let question: OnboardingQuestion
    let selected: String?
    let onPick: (String) -> Void

    private var isNumeric: Bool {
        question.options.allSatisfy { Int($0.label) != nil }
    }

    var body: some View {
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs),
            count: isNumeric ? question.options.count : 2
        )
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                ForEach(question.options) { option in
                    ChoiceChip(
                        title: option.label,
                        detail: option.detail,
                        isNumber: isNumeric,
                        isSelected: option.id == selected
                    ) { onPick(option.id) }
                    .accessibilityLabel(isNumeric ? "\(option.label) days a week" : option.label)
                }
            }
            if isNumeric {
                Text("Days a week")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
    }
}
