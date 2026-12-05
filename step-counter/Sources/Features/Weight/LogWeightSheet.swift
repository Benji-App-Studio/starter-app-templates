import SwiftData
import SwiftUI

struct LogWeightSheet: View {
    @Environment(Profile.self) private var profile
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WeightEntry.date, order: .reverse) private var entries: [WeightEntry]
    @State private var kilograms: Double?
    @State private var date = Date.now
    @State private var saved = false

    private var value: Double { kilograms ?? entries.first?.kilograms ?? profile.weightKg }
    /// 0.1 kg or 0.2 lb a press.
    private var step: Double { profile.units == .metric ? 0.1 : 0.2 / 2.204_62 }

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.xl) {
                ValueStepper(value: Formats.weight(value, units: profile.units), unit: profile.units.weightSymbol,
                             canDecrease: value > 30, canIncrease: value < 300,
                             decrease: { adjust(-step) }, increase: { adjust(step) })
                    .card(padding: Theme.Spacing.lg)
                DatePicker("Date", selection: $date, in: ...Date.now)
                    .foregroundStyle(Theme.ink)
                    .card()
                Spacer()
                PrimaryButton(title: "Save") { save() }
            }
            .padding(Theme.Spacing.gutter)
            .background(Theme.background)
            .navigationTitle("Log weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sensoryFeedback(.selection, trigger: kilograms)
            .sensoryFeedback(.success, trigger: saved)
        }
        .presentationDetents([.medium, .large])
    }

    private func adjust(_ delta: Double) {
        withAnimation(Motion.quick) { kilograms = (value + delta) }
    }

    private func save() {
        context.insert(WeightEntry(date: date, kilograms: (value * 10).rounded() / 10))
        try? context.save()
        if date >= (entries.first?.date ?? .distantPast) { profile.weightKg = value }
        saved = true
        dismiss()
    }
}
