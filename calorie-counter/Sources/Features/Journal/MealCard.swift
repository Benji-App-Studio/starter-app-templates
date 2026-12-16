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
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            HStack(spacing: Theme.Spacing.sm) {
                Art("meal-\(meal.rawValue)", height: Theme.Size.mealIcon)
                    .frame(width: Theme.Size.mealIcon)
                VStack(alignment: .leading, spacing: 2) {
                    Text(meal.label)
                        .font(Theme.Typeface.bodyBold)
                        .foregroundStyle(Theme.ink)
                    Text("\(eaten) / \(meal.budget(of: target)) Cal")
                        .font(Theme.Typeface.footnote)
                        .foregroundStyle(Theme.muted)
                        .monospacedDigit()
                }
                Spacer()
                Button(action: onAdd) {
                    Image(systemName: "plus")
                        .font(.callout.weight(.bold))
                        .foregroundStyle(Theme.onButton)
                        .frame(width: 34, height: 34)
                        .background(Theme.button, in: .circle)
                        .frame(width: Theme.Size.target, height: Theme.Size.target)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Add to \(meal.label)")
            }
            ForEach(logs) { log in
                Button { onEdit(log) } label: {
                    Text("\(log.name)  \(Text("\(log.calories) Cal").foregroundStyle(Theme.muted))")
                        .foregroundStyle(Theme.body)
                        .font(Theme.Typeface.callout)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.target - Theme.Spacing.xs, alignment: .leading)
                        .padding(.leading, Theme.Size.mealIcon + Theme.Spacing.sm)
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
        // An empty meal is a plain row with a hairline under it; once food is in, it becomes a card.
        .padding(.horizontal, logs.isEmpty ? 0 : Theme.Spacing.sm)
        .padding(.vertical, logs.isEmpty ? Theme.Spacing.xs : Theme.Spacing.sm)
        .background {
            if !logs.isEmpty {
                RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline, lineWidth: 1.5)
            }
        }
        .overlay(alignment: .bottom) {
            if logs.isEmpty {
                Rectangle().fill(Theme.hairline).frame(height: 1)
            }
        }
    }
}
