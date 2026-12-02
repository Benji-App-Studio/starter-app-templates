import SwiftUI

/// A form line: the label above, the field, an optional unit, and a rule under it. When the value
/// cannot be used, the rule turns the over color and the reason prints right under it.
struct LabeledField: View {
    let label: String
    let prompt: String
    @Binding var text: String
    var unit: String?
    var keyboard: UIKeyboardType = .default
    var error: String?
    let field: LogField
    var focus: FocusState<LogField?>.Binding
    var onSubmit: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            HStack(spacing: Theme.Spacing.xs) {
                TextField(prompt, text: $text)
                    .font(keyboard == .default ? Theme.Typeface.body : Theme.Typeface.grams)
                    .keyboardType(keyboard)
                    .submitLabel(.next)
                    .onSubmit(onSubmit)
                    .focused(focus, equals: field)
                    .accessibilityLabel(unit.map { "\(label), \($0)" } ?? label)
                    .accessibilityHint(error ?? "")
                if let unit {
                    Text(unit)
                        .font(Theme.Typeface.gramsSmall)
                        .foregroundStyle(Theme.secondary)
                        .accessibilityHidden(true)
                }
            }
            .frame(minHeight: Theme.Size.tapTarget)
            LabelRule(weight: error == nil ? Theme.Rule.hair : Theme.Rule.medium, color: error == nil ? Theme.ink : Theme.over)
            if let error {
                FieldError(message: error)
                    .transition(.opacity)
            }
        }
        .id(field)
        .animation(Motion.quick, value: error)
    }
}
