import SwiftUI

/// Name, calories and grams typed by hand. Calories are required; grams may stay empty.
struct ManualEntryForm: View {
    @Binding var entry: ManualEntry
    var focus: FocusState<LogField?>.Binding
    let onBack: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            LabeledField(label: "Food", prompt: "What did you eat?", text: $entry.name, field: .name, focus: focus)
                .textInputAutocapitalization(.sentences)
            LabeledField(label: "Calories", prompt: "0", text: $entry.calories, unit: "kcal", keyboard: .numberPad, field: .calories, focus: focus)
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                LabeledField(label: "Protein", prompt: "0", text: $entry.protein, unit: "g", keyboard: .decimalPad, field: .protein, focus: focus)
                LabeledField(label: "Carbs", prompt: "0", text: $entry.carbs, unit: "g", keyboard: .decimalPad, field: .carbs, focus: focus)
                LabeledField(label: "Fat", prompt: "0", text: $entry.fat, unit: "g", keyboard: .decimalPad, field: .fat, focus: focus)
            }
            TextLink(title: "Back to the food list", underlined: true, action: onBack)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
        }
    }
}
