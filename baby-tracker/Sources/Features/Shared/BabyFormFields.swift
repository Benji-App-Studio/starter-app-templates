import SwiftUI

/// Name, born or due, date, sex and first baby, as separate paper field boxes.
/// Used by onboarding and the Account child editor.
struct BabyFormFields: View {
    @Binding var form: BabyFormState
    var showsArrival = true

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if showsArrival {
                SegmentedPicker(options: [(true, "Born"), (false, "On the way")], selection: $form.isBorn)
            }
            FloatingTextField(label: "Your baby's first name", text: $form.name)
            DateFieldBox(label: form.isBorn ? "Birthdate" : "Due date", date: $form.birthDate, range: form.dateRange)
            LabeledFieldRow(label: "Sex") {
                PillSegment(options: [(BabySex.boy, "Boy"), (.girl, "Girl"), (.none, "Not sure")], selection: $form.sex)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Is this your first baby?")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: Theme.Spacing.sm) {
                    AnswerCard(title: "Yes", isOn: form.isFirst) { form.isFirst = true }
                    AnswerCard(title: "No", isOn: !form.isFirst) { form.isFirst = false }
                }
                .sensoryFeedback(.selection, trigger: form.isFirst)
            }
            .padding(.top, Theme.Spacing.xs)
        }
        .onChange(of: form.isBorn) {
            form.fitDate()
        }
    }
}
