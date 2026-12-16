import SwiftUI

/// Straight on the header tint: eaten on the left, the ring, burned on the right, then the macro
/// bars. The chevron opens a card of macro rings with the grams.
struct CalorieSummary: View {
    let totals: Totals
    let burned: Int
    let target: Int
    let macroGoals: Macros
    @State private var showsMacros = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // At accessibility text sizes the rows stack, so numbers and words never break mid-way.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: Theme.Spacing.md))
                                                  : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
        VStack(spacing: Theme.Spacing.md) {
            layout {
                stat(totals.calories, "Eaten")
                CalorieRing(eaten: totals.calories - burned, target: target)
                stat(burned, "Burned")
            }
            layout {
                MacroBar(label: "Fat", eaten: totals.fat, goal: macroGoals.fat, color: Theme.fat)
                MacroBar(label: "Protein", eaten: totals.protein, goal: macroGoals.protein, color: Theme.protein)
                MacroBar(label: "Carbs", eaten: totals.carbs, goal: macroGoals.carbs, color: Theme.carbs)
            }
            .padding(.horizontal, Theme.Spacing.sm)
            Button {
                withAnimation(reduceMotion ? nil : Motion.step) { showsMacros.toggle() }
            } label: {
                Image(systemName: "chevron.down")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.body)
                    .rotationEffect(.degrees(showsMacros ? 180 : 0))
                    .frame(width: Theme.Size.target, height: 28)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(showsMacros ? "Hide macronutrients" : "Show macronutrients")
            if showsMacros {
                macroCard
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private var macroCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Macronutrients")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            MacroRingRow(count: 3) {
                MacroRing(label: "Fat", grams: Int(totals.fat.rounded()), color: Theme.fat, goal: Int(macroGoals.fat))
                MacroRing(label: "Protein", grams: Int(totals.protein.rounded()), color: Theme.protein, goal: Int(macroGoals.protein))
                MacroRing(label: "Carbs", grams: Int(totals.carbs.rounded()), color: Theme.carbs, goal: Int(macroGoals.carbs))
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private func stat(_ value: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value, format: .number)
                .font(Theme.Typeface.lead.weight(.bold))
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.body)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
