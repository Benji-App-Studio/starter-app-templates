import SwiftUI

/// The daily target as a boxed label: the calories in compressed black with − and + squares, then
/// protein, carbs and fat in grams with their color keys. Changing the target updates every row.
struct PlanCard: View {
    @Binding var target: Int
    let macros: Macros
    let isCustom: Bool
    let suggested: Int
    let onUseSuggested: () -> Void

    @ScaledMetric(relativeTo: .largeTitle) private var figureSize = Theme.Typeface.mastheadSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: Theme.Spacing.xs) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(target, format: .number)
                        .font(Theme.Typeface.masthead(size: figureSize))
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText(value: Double(target)))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text("kcal a day")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Calories a day")
                .accessibilityValue("\(target.formatted()) kilocalories")
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: step(by: TargetMath.step)
                    case .decrement: step(by: -TargetMath.step)
                    @unknown default: break
                    }
                }
                Spacer(minLength: Theme.Spacing.xs)
                StepSquare(title: "Less", systemImage: "minus", isEnabled: target > TargetMath.minimum) {
                    step(by: -TargetMath.step)
                }
                StepSquare(title: "More", systemImage: "plus", isEnabled: target < TargetMath.maximum) {
                    step(by: TargetMath.step)
                }
            }
            Text(isCustom ? "Set by you" : "Suggested from your answers")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .padding(.top, Theme.Spacing.xxs)
                .padding(.bottom, Theme.Spacing.sm)

            LabelRule(weight: Theme.Rule.heavy)
            PlanMacroLine(name: "Protein", grams: macros.protein, color: Theme.protein)
            LabelRule(color: Theme.hairline)
            PlanMacroLine(name: "Carbs", grams: macros.carbs, color: Theme.carbs)
            LabelRule(color: Theme.hairline)
            PlanMacroLine(name: "Fat", grams: macros.fat, color: Theme.fat)
            LabelRule(weight: Theme.Rule.heavy)

            Text("Protein, carbs and fat follow a \(TargetMath.split.protein), \(TargetMath.split.carbs) and \(TargetMath.split.fat) percent split of your calories.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, Theme.Spacing.xs)

            if isCustom {
                TextLink(title: "Back to the suggested \(suggested.formatted()) kcal", underlined: true, action: onUseSuggested)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
            }
        }
        .padding(Theme.Spacing.sm)
        .overlay {
            Rectangle()
                .strokeBorder(Theme.ink, lineWidth: Theme.Rule.frame)
        }
    }

    private func step(by amount: Int) {
        target = min(TargetMath.maximum, max(TargetMath.minimum, target + amount))
    }
}
