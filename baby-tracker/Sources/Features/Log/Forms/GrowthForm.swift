import SwiftUI

/// Date, weight, height and head size, each typed in place. Any one is enough to save.
struct GrowthForm: View {
    @Bindable var draft: LogDraft

    var body: some View {
        FormGroup {
            LogDateRow(label: "Date", date: $draft.start, components: .date)
            InlineNumberRow(label: "Weight", unit: "kg", value: $draft.weightKg)
            InlineNumberRow(label: "Height", unit: "cm", value: $draft.heightCm, fractionDigits: 1)
            InlineNumberRow(label: "Head Size", unit: "cm", value: $draft.headCm, fractionDigits: 1)
        }
    }
}
