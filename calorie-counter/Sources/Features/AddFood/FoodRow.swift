import SwiftUI

/// A food in the search: how big its bite is, its amount and calories, and a plus that logs it at once.
struct FoodRow: View {
    let item: Repeat
    let goal: Int
    let onOpen: () -> Void
    let onAdd: () -> Void
    @State private var ticks = 0

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button(action: onOpen) {
                HStack(spacing: Theme.Spacing.sm) {
                    MiniDonut(eaten: Double(item.calories) / Double(max(goal, 1)), size: 38)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(item.food.name).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                        Text("\(amount), \(item.calories.formatted()) kcal").font(Theme.Typeface.footnote).foregroundStyle(Theme.muted)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, Theme.Spacing.xs)
                .contentShape(.rect)
            }
            .buttonStyle(.press)
            .accessibilityHint("Opens the amount")
            Button {
                ticks += 1
                onAdd()
            } label: {
                Image(systemName: ticks > 0 ? "checkmark" : "plus")
                    .font(.system(.body, design: .rounded).weight(.bold))
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .foregroundStyle(ticks > 0 ? Theme.onButton : Theme.ink)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 40, height: 40)
                    .background(ticks > 0 ? Theme.button : Theme.inset, in: .circle)
                    .frame(width: Theme.Size.target + 4, height: Theme.Size.target + 4)
                    .contentShape(.rect)
            }
            .buttonStyle(.press)
            .accessibilityLabel("Add \(item.food.name)")
        }
        .task(id: ticks) {
            guard ticks > 0 else { return }
            try? await Task.sleep(for: .seconds(1.4))
            if !Task.isCancelled { withAnimation(Motion.quick) { ticks = 0 } }
        }
    }

    private var amount: String {
        item.servings == 1 ? item.food.serving : "\(Units.number(item.servings)) × \(item.food.serving)"
    }
}
