import SwiftUI

/// Name, calories and grams typed by hand. Calories are required; grams may stay empty. Return and
/// the keyboard's Next move down the form; a value that cannot be used is explained under its field.
struct ManualEntryForm: View {
    @Binding var entry: ManualEntry
    /// Set after a failed Add, so an empty calories field is flagged too.
    let showsMissing: Bool
    var focus: FocusState<LogField?>.Binding
    let onNext: (LogField) -> Void
    let onBack: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            LabeledField(label: "Food", prompt: "What did you eat?", text: $entry.name, field: .name, focus: focus) {
                onNext(.name)
            }
            .textInputAutocapitalization(.sentences)
            LabeledField(
                label: "Calories",
                prompt: "0",
                text: $entry.calories,
                unit: "kcal",
                keyboard: .numberPad,
                error: entry.caloriesProblem(requireValue: showsMissing),
                field: .calories,
                focus: focus
            )
            AdaptiveStack(stackedSpacing: Theme.Spacing.md) {
                gramsField("Protein", text: $entry.protein, field: .protein)
                gramsField("Carbs", text: $entry.carbs, field: .carbs)
                gramsField("Fat", text: $entry.fat, field: .fat)
            }
            TextLink(title: "Back to the food list", underlined: true, action: onBack)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
        }
    }

    private func gramsField(_ label: String, text: Binding<String>, field: LogField) -> LabeledField {
        LabeledField(
            label: label,
            prompt: "0",
            text: text,
            unit: "g",
            keyboard: .decimalPad,
            error: ManualEntry.gramsProblem(text.wrappedValue),
            field: field,
            focus: focus
        )
    }
}
