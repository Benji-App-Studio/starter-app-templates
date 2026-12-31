import SwiftUI

/// "Breakfast · 420 kcal" over a meal section, with a plus that adds a meal to that slot.
struct MealSectionHeader: View {
    let slot: MealSlot
    let kcal: Int
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Text(slot.title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            if kcal > 0 {
                Text("\(kcal.formatted()) kcal")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.muted)
                    .contentTransition(.numericText())
            }
            Spacer(minLength: Theme.Spacing.sm)
            Button(action: onAdd) {
                Image(systemName: "plus")
                    .font(Theme.Icon.large)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Add \(slot.title.lowercased())")
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
