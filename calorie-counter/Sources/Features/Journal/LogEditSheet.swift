import SwiftData
import SwiftUI

/// A logged food, opened from its meal: change the servings or delete it.
struct LogEditSheet: View {
    let log: FoodLog
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var servings = 1.0
    @State private var confirmsDelete = false

    var body: some View {
        let scale = servings / max(log.servings, 0.1)
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(Int((Double(log.calories) * scale).rounded()), format: .number)
                            .font(Theme.Typeface.bigNumber)
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText())
                        Text("Cal · \(log.meal.label)")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                    Stepper(value: $servings, in: 0.5...10, step: 0.5) {
                        Text("\(servings.formatted()) serving\(servings == 1 ? "" : "s")")
                            .font(Theme.Typeface.bodyBold)
                            .foregroundStyle(Theme.ink)
                    }
                    .padding(Theme.Spacing.md)
                    .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.field))
                    MacroRingRow(count: 3) {
                        MacroRing(label: "Carbs", grams: Int(log.carbs * scale), color: Theme.carbs)
                        MacroRing(label: "Protein", grams: Int(log.protein * scale), color: Theme.protein)
                        MacroRing(label: "Fat", grams: Int(log.fat * scale), color: Theme.fat)
                    }
                }
                .padding(Theme.Spacing.gutter)
                .animation(Motion.quick, value: servings)
            }
            .safeAreaInset(edge: .bottom) {
                Button("Save") { save(scale: scale) }
                    .buttonStyle(.primary)
                    .disabled(servings == log.servings)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.xs)
            }
            .navigationTitle(log.name)
            // Only stepper presses (half a serving), not the value loaded on appear.
            .sensoryFeedback(trigger: servings) { old, new in
                abs(new - old) == 0.5 ? (new > old ? .increase : .decrease) : nil
            }
            .sensoryFeedback(.warning, trigger: confirmsDelete) { _, open in open }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                        .tint(Theme.over)
                }
            }
            .confirmationDialog("Delete \(log.name)?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive) {
                    context.delete(log)
                    dismiss()
                }
            }
        }
        .presentationDetents([.medium, .large])
        .onAppear { servings = log.servings }
    }

    private func save(scale: Double) {
        log.calories = Int((Double(log.calories) * scale).rounded())
        log.protein *= scale
        log.carbs *= scale
        log.fat *= scale
        log.servings = servings
        dismiss()
    }
}
