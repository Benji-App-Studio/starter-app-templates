import SwiftUI

/// One meal slot for today: its total against the suggested share, the meals in it and an add button.
struct MealSlotCard: View {
    let slot: MealSlot
    let meals: [MealEntry]
    let target: Int
    let onAdd: () -> Void
    let onOpen: (MealEntry) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var eaten: Int { meals.reduce(0) { $0 + $1.kilocalories } }
    private var suggested: Int { Int(Double(target) * slot.share) }

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let item = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout())
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.sm) {
                if !stacked {
                    Image(systemName: slot.symbol)
                        .foregroundStyle(Theme.apricot)
                        .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                        .background(Theme.apricotSoft, in: .circle)
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(slot.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                    Text("\(eaten) of \(suggested) kcal")
                        .font(Theme.Typeface.caption.monospacedDigit())
                        .foregroundStyle(Theme.muted)
                        .contentTransition(.numericText())
                }
                Spacer()
                Button("Add to \(slot.title)", systemImage: "plus", action: onAdd)
                    .labelStyle(.iconOnly)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .background(Theme.accent, in: .circle)
                    .buttonStyle(PressStyle())
            }
            ForEach(meals) { meal in
                Button { onOpen(meal) } label: {
                    item {
                        Text(meal.name).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                            .lineLimit(stacked ? nil : 1)
                            .multilineTextAlignment(.leading)
                        if meal.isFavorite {
                            Image(systemName: "heart.fill").font(.caption).foregroundStyle(Theme.danger)
                                .accessibilityLabel("Favourite")
                        }
                        if !stacked { Spacer() }
                        Text("\(meal.kilocalories) kcal").font(Theme.Typeface.callout.monospacedDigit()).foregroundStyle(Theme.muted)
                    }
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget, alignment: .leading)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .transition(.opacity)
            }
        }
        .card()
        .animation(Motion.quick, value: meals.count)
    }
}
