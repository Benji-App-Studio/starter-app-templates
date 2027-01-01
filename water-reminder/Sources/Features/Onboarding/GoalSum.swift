import SwiftUI

/// The sum behind the goal, line by line. Nothing is hidden behind a "calculating" page.
struct GoalSum: View {
    let answers: GoalAnswers
    let unit: VolumeUnit
    let weightUnit: WeightUnit

    var body: some View {
        let parts = GoalMath.parts(answers)
        VStack(spacing: 0) {
            ForEach(parts) { part in
                HStack(alignment: .firstTextBaseline) {
                    Text(name(part)).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
                    Spacer(minLength: Theme.Spacing.xs)
                    Text("\(part.id != .weight && part.ml > 0 ? "+" : "")\(Volume.amount(part.ml, in: unit))")
                        .font(Theme.Typeface.strong)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .fixedSize()
                }
                .frame(minHeight: 38)
                .accessibilityElement(children: .combine)
                if part.id != parts.last?.id { RowLine() }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func name(_ part: GoalMath.Part) -> String {
        switch part.id {
        case .weight: weightUnit == .kg ? "\(answers.kilograms) kg" : "\(answers.pounds) lbs"
        case .body: answers.sex?.title ?? ""
        case .movement: answers.activity?.short ?? ""
        case .weather: "\(answers.weather?.title ?? "") weather"
        }
    }
}
