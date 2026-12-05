import SwiftUI

/// Date, weight, height and head size. Any one is enough to save.
struct GrowthForm: View {
    @Bindable var draft: LogDraft

    var body: some View {
        FormGroup {
            DateRow(label: "Date", date: $draft.start, components: .date)
            NumberRow(label: "Weight", unit: "kg", value: $draft.weightKg)
            NumberRow(label: "Height", unit: "cm", value: $draft.heightCm)
            NumberRow(label: "Head Size", unit: "cm", value: $draft.headCm)
        }
    }
}
