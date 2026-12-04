import SwiftData
import SwiftUI

/// A logged meal: its numbers, a favourite toggle and delete with a confirm.
struct MealDetailSheet: View {
    @Bindable var meal: MealEntry

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var confirmsDelete = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            SheetHeader(title: meal.name) { dismiss() }
            Text("\(meal.mealSlot.title) · \(meal.date.formatted(date: .omitted, time: .shortened))")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
            Text("\(meal.kilocalories) kcal")
                .font(Theme.Typeface.bigNumber.monospacedDigit())
                .foregroundStyle(Theme.ink)
            HStack(spacing: Theme.Spacing.xs) {
                MacroPill(title: "Carbs", grams: meal.carbs, color: Theme.apricot)
                MacroPill(title: "Protein", grams: meal.protein, color: Theme.accent)
                MacroPill(title: "Fat", grams: meal.fat, color: Theme.success)
            }
            Toggle(isOn: $meal.isFavorite) {
                Label("Favourite", systemImage: meal.isFavorite ? "heart.fill" : "heart")
                    .font(Theme.Typeface.headline)
                    .contentTransition(.symbolEffect(.replace))
            }
            .tint(Theme.danger)
            .card()
            Spacer()
            Button(role: .destructive) { confirmsDelete = true } label: {
                Text("Delete meal")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.danger)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                    .background(Theme.danger.opacity(0.12), in: .capsule)
            }
            .buttonStyle(PressStyle())
        }
        .padding(Theme.Spacing.gutter)
        .background(Theme.background)
        .presentationDetents([.medium, .large])
        .sensoryFeedback(.selection, trigger: meal.isFavorite)
        .confirmationDialog("Delete this meal?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                context.delete(meal)
                try? context.save()
                dismiss()
            }
        }
    }
}
