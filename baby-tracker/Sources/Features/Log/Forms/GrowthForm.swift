import SwiftUI

/// Date, weight, height and head size, each typed in place. Any one is enough to save.
struct GrowthForm: View {
    @Bindable var draft: LogDraft
    @Environment(AppModel.self) private var model

    var body: some View {
        let unit = model.units.body
        FormGroup {
            LogDateRow(label: "Date", date: $draft.start, components: .date)
            WeightRow(kg: $draft.weightKg)
            InlineNumberRow(label: "Height", unit: unit.lengthTitle, value: $draft.heightCm[length: unit], fractionDigits: 1)
            InlineNumberRow(label: "Head size", unit: unit.lengthTitle, value: $draft.headCm[length: unit], fractionDigits: 1)
        }
    }
}
