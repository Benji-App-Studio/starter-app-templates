import SwiftUI

/// Name, born or due, date, sex and first baby, in one form block.
struct BabyFormFields: View {
    @Binding var form: BabyFormState
    var showsArrival = true

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if showsArrival {
                SegmentedPicker(options: [(true, "Born"), (false, "On the way")], selection: $form.isBorn)
            }
            FormGroup {
                FormRow(label: "Name") {
                    TextField("Baby's name", text: $form.name)
                        .multilineTextAlignment(.trailing)
                        .textContentType(.givenName)
                        .submitLabel(.done)
                }
                DateRow(label: form.isBorn ? "Birthdate" : "Due date", date: $form.birthDate,
                        components: .date, range: form.dateRange)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                SectionLabel(text: "Sex")
                SegmentedPicker(options: [(BabySex.boy, "Boy"), (.girl, "Girl"), (.none, "Not sure yet")], selection: $form.sex)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                SectionLabel(text: "First baby?")
                SegmentedPicker(options: [(true, "Yes"), (false, "No")], selection: $form.isFirst)
            }
        }
        .onChange(of: form.isBorn) {
            form.birthDate = min(max(form.birthDate, form.dateRange.lowerBound), form.dateRange.upperBound)
        }
    }
}
