import SwiftUI

/// A form line: the label above, the field, an optional unit, and an ink rule under it.
struct LabeledField: View {
    let label: String
    let prompt: String
    @Binding var text: String
    var unit: String?
    var keyboard: UIKeyboardType = .default
    let field: LogField
    var focus: FocusState<LogField?>.Binding

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            HStack(spacing: Theme.Spacing.xs) {
                TextField(prompt, text: $text)
                    .font(keyboard == .default ? Theme.Typeface.body : Theme.Typeface.grams)
                    .keyboardType(keyboard)
                    .focused(focus, equals: field)
                    .accessibilityLabel(label)
                if let unit {
                    Text(unit)
                        .font(Theme.Typeface.gramsSmall)
                        .foregroundStyle(Theme.secondary)
                        .accessibilityHidden(true)
                }
            }
            .frame(minHeight: Theme.Size.tapTarget)
            LabelRule(weight: Theme.Rule.hair)
        }
    }
}
