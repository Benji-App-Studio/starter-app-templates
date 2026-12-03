import SwiftData
import SwiftUI

/// One meal: icon, name, calories logged of the suggested share, the foods, and the "+" to add.
struct MealCard: View {
    let meal: Meal
    let logs: [FoodLog]
    let target: Int
    let onAdd: () -> Void
    let onEdit: (FoodLog) -> Void
    let onDelete: (FoodLog) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let eaten = logs.reduce(0) { $0 + $1.calories }
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                Art("meal-\(meal.rawValue)", height: Theme.Size.mealIcon)
                    .frame(width: Theme.Size.mealIcon)
                VStack(alignment: .leading, spacing: 2) {
                    Text(meal.label)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text("\(eaten) / \(meal.budget(of: target)) Cal")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .monospacedDigit()
                }
                Spacer()
                Button(action: onAdd) {
                    Image(systemName: "plus")
                        .font(.body.weight(.bold))
                        .foregroundStyle(Theme.onButton)
                        .frame(width: 40, height: 40)
                        .background(Theme.button, in: .circle)
                        .frame(width: Theme.Size.target, height: Theme.Size.target)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Add to \(meal.label)")
            }
            ForEach(logs) { log in
                Button { onEdit(log) } label: {
                    HStack {
                        Text(log.name)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.body)
                            .lineLimit(1)
                        Spacer()
                        Text("\(log.calories) Cal")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                            .monospacedDigit()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.muted)
                            .accessibilityHidden(true)
                    }
                    .padding(.leading, Theme.Size.mealIcon + Theme.Spacing.sm)
                    .frame(minHeight: Theme.Size.target)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityHint("Change the servings or delete")
                .contextMenu {
                    Button("Delete", systemImage: "trash", role: .destructive) { onDelete(log) }
                }
                .accessibilityAction(named: "Delete") { onDelete(log) }
                .transition(Motion.rowTransition(reduceMotion: reduceMotion))
            }
        }
        .animation(Motion.row, value: logs.map(\.persistentModelID))
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
