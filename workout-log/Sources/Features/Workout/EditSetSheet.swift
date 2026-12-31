import SwiftData
import SwiftUI

/// Puts a saved set right: its weight and reps, or takes it out of the workout. The records of every
/// workout are worked out again after it.
struct EditSetSheet: View {
    let set: WorkoutSet
    let exerciseName: String

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focus: SetField.Kind?
    @State private var weight: Double?
    @State private var reps: Double?
    @State private var confirmsDelete = false

    /// The last set of a workout goes with the workout, not alone.
    private var canDelete: Bool { (set.workout?.completedSets.count ?? 0) > 1 }

    var body: some View {
        let units = model.units
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    HStack(spacing: Theme.Spacing.md) {
                        field("Weight (\(units.rawValue))") {
                            Scrubber(value: weight, placeholder: nil, step: units.step, range: TrainingOptions.weightRange,
                                     fractionDigits: 1, label: "Weight in \(units.rawValue)", focus: $focus, field: .weight) { weight = $0 }
                        }
                        field("Reps") {
                            Scrubber(value: reps, placeholder: nil, step: 1, range: TrainingOptions.repsRange,
                                     fractionDigits: 0, label: "Reps", focus: $focus, field: .reps) { reps = $0 }
                        }
                    }
                    .padding(Theme.Spacing.md)
                    .cardBackground()
                    if canDelete {
                        Button("Delete set", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.danger)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .confirmationDialog("Delete this set?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                                Button("Delete set", role: .destructive, action: delete)
                            } message: {
                                Text("It leaves this workout, and your records are worked out again.")
                            }
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                ActionDock(title: "Save set", isEnabled: reps != nil, action: save)
            }
            .navigationTitle("\(exerciseName), set \(set.setNumber)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .onAppear {
            weight = set.weightKg.map(units.display)
            reps = set.reps.map(Double.init)
        }
    }

    private func field(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            content()
        }
        .frame(maxWidth: .infinity)
    }

    private func save() {
        guard let reps else { return }
        // An untouched weight keeps its exact kilograms.
        let isSame = weight == set.weightKg.map(model.units.display)
        WorkoutActions.update(set, weightKg: isSame ? set.weightKg : weight.map(model.units.toKilograms),
                              reps: Int(reps.rounded()), in: context)
        dismiss()
    }

    /// Closes the sheet first, so nothing on screen reads a deleted set.
    private func delete() {
        let doomed = set
        dismiss()
        Task {
            try? await Task.sleep(for: Motion.deleteAfterLeaving)
            WorkoutActions.removeSavedSet(doomed, in: context)
        }
    }
}
