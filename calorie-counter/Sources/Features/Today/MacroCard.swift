import SwiftUI

/// The grams of the day next to their goals, in the colors of the sprinkles. Premium adds the values below.
struct MacroCard: View {
    let totals: Totals
    let goals: Macros
    let saltFirst: Bool
    @Environment(AppModel.self) private var model
    @State private var isOpen = false
    @State private var lock: PremiumLock?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("What is in it")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            MacroBar(name: "Carbs", grams: totals.carbs, goal: goals.carbs, color: Theme.carbs)
            MacroBar(name: "Protein", grams: totals.protein, goal: goals.protein, color: Theme.protein)
            MacroBar(name: "Fat", grams: totals.fat, goal: goals.fat, color: Theme.fat)
            RowLine()
            Button {
                guard model.entitled else { return lock = .nutrients }
                withAnimation(Motion.reduced(Motion.step, reduceMotion)) { isOpen.toggle() }
            } label: {
                HStack {
                    Text("Fibre, sugars, fat and salt").font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                    Spacer(minLength: Theme.Spacing.xs)
                    Image(systemName: model.entitled ? "chevron.down" : "lock.fill")
                        .font(.system(.footnote, design: .rounded).weight(.bold))
                        .foregroundStyle(Theme.muted)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .frame(minHeight: Theme.Size.target)
                .contentShape(.rect)
            }
            .buttonStyle(.press)
            .accessibilityValue(model.entitled ? isOpen ? "Open" : "Closed" : "Premium")
            if isOpen, model.entitled {
                NutrientRows(totals: totals, calories: model.dailyTarget, saltFirst: saltFirst)
                    .transition(Motion.row(reduceMotion: reduceMotion))
            }
        }
        .card()
        .clipped()
        .paywall($lock)
    }
}

/// "Protein 62 of 110 g" over its bar.
struct MacroBar: View {
    let name: String
    let grams: Double
    let goal: Double
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(name).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Text("\(Int(grams.rounded())) of \(Int(goal)) g")
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(Theme.body)
            }
            ShareBar(share: grams / max(goal, 1), color: color)
        }
        .accessibilityElement(children: .combine)
    }
}
