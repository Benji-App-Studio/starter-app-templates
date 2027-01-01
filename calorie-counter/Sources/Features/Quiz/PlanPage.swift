import SwiftUI

/// The end of the quiz: the finished donut, what its sprinkles mean, and when the goal is likely.
struct PlanPage: View {
    let answers: QuizAnswers
    let target: Int
    let isChange: Bool
    let onNext: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                QuizTitle(title: title, detail: "\(target.formatted()) calories. You can eat anything; what you log takes a bite.")
                macros
                if let note = answers.care.note {
                    Label {
                        Text(note).font(Theme.Typeface.callout).foregroundStyle(Theme.ink)
                    } icon: {
                        Image(systemName: "heart.fill").foregroundStyle(Theme.accent)
                    }
                    .card()
                }
                if let goal = answers.targetKg, let weight = answers.weightKg,
                   let date = Prediction.goalDate(answers, target: target, start: .now) {
                    ForecastCard(start: answers.weightText(weight), goal: answers.weightText(goal), date: date, falls: goal < weight)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .scrollBounceBehavior(.basedOnSize)
        .footBar {
            Button(isChange ? "Use this plan" : "Looks good", action: onNext).buttonStyle(.primary)
        }
    }

    private var title: String { answers.name.isEmpty ? "This is your day" : "\(answers.name), this is your day" }

    private var macros: some View {
        let goals = TargetMath.macroTargets(calories: target)
        return VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Your sprinkles")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            row("Carbs", "energy for the day", goals.carbs, Theme.carbs)
            row("Protein", "muscles, and feeling full", goals.protein, Theme.protein)
            row("Fat", "flavour and vitamins", goals.fat, Theme.fat)
        }
        .card()
    }

    private func row(_ name: String, _ detail: String, _ grams: Double, _ color: Color) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Capsule().fill(color).frame(width: 22, height: 9).rotationEffect(.degrees(-32)).frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 0) {
                Text(name).font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                Text(detail).font(Theme.Typeface.footnote).foregroundStyle(Theme.muted)
            }
            Spacer(minLength: Theme.Spacing.xs)
            Text("\(Int(grams)) g").font(Theme.Typeface.number).foregroundStyle(Theme.ink)
        }
        .accessibilityElement(children: .combine)
    }
}
