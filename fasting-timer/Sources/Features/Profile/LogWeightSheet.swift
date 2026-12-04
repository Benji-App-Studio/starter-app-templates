import SwiftData
import SwiftUI

/// "Log weight": two wheels in the person's units, saved as a new weigh-in for today.
struct LogWeightSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    @State private var whole = 70
    @State private var tenth = 0
    @State private var date = Date.now
    @State private var saves = 0

    private var metric: Bool { model.profile.usesMetric }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            SheetHeader(title: "Log weight") { dismiss() }
            HStack(spacing: 0) {
                Picker("Whole", selection: $whole) {
                    ForEach(metric ? 30...250 : 66...550, id: \.self) { Text("\($0)").tag($0) }
                }
                Picker("Tenths", selection: $tenth) {
                    ForEach(0...9, id: \.self) { Text(".\($0)").tag($0) }
                }
                Text(Units.weightUnit(metric: metric)).font(Theme.Typeface.headline).foregroundStyle(Theme.muted)
                    .padding(.trailing, Theme.Spacing.md)
            }
            .pickerStyle(.wheel)
            .frame(height: Theme.Size.wheel)
            .card(padding: Theme.Spacing.xs)
            DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: .date)
                .font(Theme.Typeface.headline)
                .card()
            Spacer()
            PrimaryButton(title: "Save", action: save)
        }
        .padding(Theme.Spacing.gutter)
        .background(Theme.background)
        .presentationDetents([.large])
        .sensoryFeedback(.success, trigger: saves)
        .onAppear {
            let latest = weights.first?.kilograms ?? model.profile.startWeightKg
            let display = (Units.weightValue(latest, metric: metric) * 10).rounded() / 10
            whole = Int(display)
            tenth = Int(((display - Double(Int(display))) * 10).rounded()) % 10
        }
    }

    private func save() {
        let display = Double(whole) + Double(tenth) / 10
        context.insert(WeightEntry(date: date, kilograms: Units.kilograms(fromDisplay: display, metric: metric)))
        try? context.save()
        saves += 1
        dismiss()
    }
}
