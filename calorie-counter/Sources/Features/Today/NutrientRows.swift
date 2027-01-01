import SwiftUI

/// The values below the macros next to the usual advice for adults: fibre as a goal, saturated fat and
/// salt as an upper line. Sugars have no line, because fruit and milk count in them too.
struct NutrientRows: View {
    let totals: Totals
    let calories: Int
    let saltFirst: Bool

    private struct Row: Identifiable {
        let id: String
        let value: String
        let advice: String
        let share: Double?
        let color: Color
    }

    private var rows: [Row] {
        let now = totals.nutrients
        let fiber = TargetMath.macroTargets(calories: calories).fiber
        // At most a tenth of the calories from saturated fat; 2,300 mg sodium is about 5.8 g salt.
        let saturated = (Double(calories) * 0.1 / 9).rounded()
        let salt = Row(id: "Salt", value: "\(Units.number(now.sodium * 2.54 / 1000)) g", advice: "best under 6 g", share: now.sodium / 2300, color: Theme.water)
        let others = [
            Row(id: "Fibre", value: "\(Int(now.fiber.rounded())) g", advice: "goal \(Int(fiber)) g", share: now.fiber / max(fiber, 1), color: Theme.fiber),
            Row(id: "Sugars", value: "\(Int(now.sugars.rounded())) g", advice: "fruit and milk count too", share: nil, color: Theme.accent),
            Row(id: "Saturated fat", value: "\(Int(now.saturatedFat.rounded())) g", advice: "best under \(Int(saturated)) g", share: now.saturatedFat / max(saturated, 1), color: Theme.fat),
        ]
        return saltFirst ? [salt] + others : others + [salt]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            ForEach(rows) { row in
                VStack(spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(row.id).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                        Text(row.advice).font(Theme.Typeface.footnote).foregroundStyle(Theme.muted)
                        Spacer(minLength: Theme.Spacing.xs)
                        Text(row.value).font(Theme.Typeface.strong.monospacedDigit()).foregroundStyle(Theme.ink)
                    }
                    if let share = row.share { ShareBar(share: share, color: row.color, height: 6) }
                }
                .accessibilityElement(children: .combine)
            }
            if totals.detailed < totals.entries {
                Text("\((totals.entries - totals.detailed).counted("food")) without these values, so the real numbers are higher.")
                    .font(Theme.Typeface.footnote)
                    .foregroundStyle(Theme.muted)
            }
        }
    }
}
