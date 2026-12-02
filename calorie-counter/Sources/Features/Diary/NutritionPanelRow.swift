import SwiftUI

/// One line of the Nutrition Facts panel: the name in heavy type with the amount beside it, the
/// share of the plan on the right, and a thin bar under it that fills toward the goal. Past the
/// goal the share, the bar and the words "over by" turn the over color.
struct NutritionPanelRow: View {
    let name: String
    let amount: String
    let eaten: Double
    let goal: Double
    let unit: String
    let color: Color
    var key: Color?
    var isLead = false

    private var fraction: Double { goal > 0 ? eaten / goal : 0 }
    private var isOver: Bool { goal > 0 && eaten > goal }
    private var percent: Int { Int((fraction * 100).rounded()) }
    private var overBy: Int { Int((eaten - goal).rounded()) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                if let key { ColorKey(color: key) }
                Text(name)
                    .font(isLead ? Theme.Typeface.section : Theme.Typeface.headline.weight(.heavy))
                    .foregroundStyle(Theme.ink)
                Text(unit.isEmpty ? amount : "\(amount) \(unit)")
                    .font(isLead ? Theme.Typeface.section.weight(.regular) : Theme.Typeface.body)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText(value: eaten))
                if isOver {
                    Text(unit.isEmpty ? "over by \(overBy.formatted())" : "over by \(overBy) \(unit)")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.over)
                }
                Spacer(minLength: Theme.Spacing.xs)
                Text("\(percent)%")
                    .font((isLead ? Theme.Typeface.section : Theme.Typeface.headline).weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(isOver ? Theme.over : Theme.ink)
                    .contentTransition(.numericText(value: Double(percent)))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)

            PanelBar(fraction: fraction, color: isOver ? Theme.over : color)
        }
        .padding(.vertical, isLead ? Theme.Spacing.sm : Theme.Spacing.xs)
    }
}
