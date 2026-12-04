import SwiftData
import SwiftUI

/// Log a weigh-in: a stepper in the user's units and the day. The newest weigh-in also becomes the
/// profile weight that ranks and calorie targets use.
struct WeighInSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    let startKg: Double
    let latestDate: Date?
    let onSave: () -> Void
    @State private var kg = 0.0
    @State private var date = Date.now

    private static let rangeKg = 30.0...300.0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    TablePanel {
                        SettingsStepperRow(
                            title: "Weight", value: Formats.weightValue(kg, model.units), unit: model.units.rawValue,
                            detail: "Weigh in at the same time of day for the steadiest line",
                            canDecrease: kg > Self.rangeKg.lowerBound, canIncrease: kg < Self.rangeKg.upperBound,
                            decrease: { step(-1) }, increase: { step(1) }
                        )
                        TableDivider()
                        DatePicker(selection: $date, in: ...Date.now, displayedComponents: .date) {
                            SettingsLabel(title: "Day", symbol: "calendar")
                        }
                        .tint(Theme.accent)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.sm)
                        .frame(minHeight: Theme.Size.row)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .background(Theme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                ActionDock(title: "Save weigh-in", action: save)
            }
            .navigationTitle("Log weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .onAppear { kg = startKg }
    }

    private func step(_ direction: Double) {
        let units = model.units
        let shown = units.display(kg) + direction * (units == .kg ? 0.5 : 1)
        kg = min(max(units.toKilograms(shown), Self.rangeKg.lowerBound), Self.rangeKg.upperBound)
    }

    private func save() {
        let rounded = (kg * 100).rounded() / 100
        context.insert(BodyWeightEntry(date: date, kg: rounded))
        try? context.save()
        if latestDate.map({ date >= $0 }) ?? true {
            model.setAnswer(String(rounded), for: ProfileKey.weightKg)
        }
        onSave()
        dismiss()
    }
}
