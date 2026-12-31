import SwiftUI

/// Name, born or on the way, and the date. Used by onboarding and the child editor.
struct BabyFormFields: View {
    @Binding var form: BabyFormState
    var showsArrival = true

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            if showsArrival {
                SegmentedPicker(options: [(true, "Born"), (false, "On the way")], selection: $form.isBorn)
            }
            FormGroup {
                FormField(label: form.isBorn ? "Your baby's first name" : "Name or nickname (optional)", text: $form.name, isName: true)
                LogDateRow(label: form.isBorn ? "Birthday" : "Due date", date: $form.birthDate, components: .date, range: form.dateRange)
            }
        }
        .onChange(of: form.isBorn) { form.fitDate() }
    }
}
