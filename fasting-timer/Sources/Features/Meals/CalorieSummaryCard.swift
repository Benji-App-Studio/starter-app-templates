import SwiftUI

/// Today's energy against the target as a ring, with carbs, protein and fat underneath.
struct CalorieSummaryCard: View {
    let meals: [MealEntry]
    let target: Int
    @Environment(\.dynamicTypeSize) private var typeSize

    private var eaten: Int { meals.reduce(0) { $0 + $1.kilocalories } }
    private var left: Int { max(0, target - eaten) }
    private var progress: Double { min(Double(eaten) / Double(max(target, 1)), 1) }

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let top = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.lg))
        let macros = stacked ? AnyLayout(VStackLayout(spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        VStack(spacing: Theme.Spacing.md) {
            top {
                ZStack {
                    Circle().stroke(Theme.track, lineWidth: Theme.Stroke.compactRing)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(eaten > target ? Theme.danger : Theme.apricot, style: StrokeStyle(lineWidth: Theme.Stroke.compactRing, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 0) {
                        Text("\(left)")
                            .font(Theme.Typeface.stat.monospacedDigit())
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText(value: Double(left)))
                        Text("kcal left").font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                }
                .frame(width: Theme.Size.cardRing, height: Theme.Size.cardRing)
                .animation(Motion.value, value: eaten)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    row("Eaten", "\(eaten.formatted()) kcal")
                    row("Daily target", "\(target.formatted()) kcal")
                    row("Meals", "\(meals.count)")
                }
            }
            macros {
                MacroPill(title: "Carbs", grams: meals.reduce(0) { $0 + $1.carbs }, color: Theme.apricot)
                MacroPill(title: "Protein", grams: meals.reduce(0) { $0 + $1.protein }, color: Theme.accent)
                MacroPill(title: "Fat", grams: meals.reduce(0) { $0 + $1.fat }, color: Theme.success)
            }
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .contain)
    }

    private func row(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
            Text(value).font(Theme.Typeface.headline.monospacedDigit()).foregroundStyle(Theme.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
