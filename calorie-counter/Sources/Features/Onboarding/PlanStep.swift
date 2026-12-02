import SwiftUI

/// The closing step: the daily target set as a full nutrition label. For 1.3 s the label shows the
/// two real numbers it is built from with the calories at the maintenance figure; then the calories
/// settle on the target and the macro lines print in.
struct PlanStep: View {
    let step: OnboardingStep
    @Binding var isReady: Bool

    @Environment(AppModel.self) private var model

    static let buildTime = Duration.milliseconds(1300)

    var body: some View {
        let answers = model.answers
        let maintenance = TargetMath.maintenance(answers: answers)
        let adjustment = TargetMath.adjustment(answers: answers)
        let target = model.suggestedTarget
        let macros = TargetMath.macroTargets(calories: target)
        let shownCalories = isReady ? target : maintenance

        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            StepHeading(title: step.title, message: step.body)
            VStack(spacing: Theme.Spacing.xs) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Calories")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                    Spacer(minLength: Theme.Spacing.sm)
                    Text(shownCalories, format: .number)
                        .font(Theme.Typeface.figureLarge)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText(value: Double(shownCalories)))
                }
                .accessibilityElement(children: .combine)
                LabelRule(weight: Theme.Rule.medium)
                PlanLine(name: "Burned on a day like yours", value: maintenance.formatted())
                LabelRule(color: Theme.hairline)
                PlanLine(name: goalLine(answers["goal"]), value: TargetMath.signed(adjustment))
                LabelRule(weight: Theme.Rule.medium)
                Group {
                    PlanLine(name: "Protein", value: "\(Int(macros.protein)) g", share: "\(TargetMath.split.protein)%", key: Theme.protein)
                    LabelRule(color: Theme.hairline)
                    PlanLine(name: "Carbs", value: "\(Int(macros.carbs)) g", share: "\(TargetMath.split.carbs)%", key: Theme.carbs)
                    LabelRule(color: Theme.hairline)
                    PlanLine(name: "Fat", value: "\(Int(macros.fat)) g", share: "\(TargetMath.split.fat)%", key: Theme.fat)
                }
                .opacity(isReady ? 1 : 0)
                .accessibilityHidden(!isReady)
                LabelRule(weight: Theme.Rule.heavy)
                Text(isReady ? "Your daily target is \(target.formatted()) kcal." : "Adding it up")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentTransition(.opacity)
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
        .animation(Motion.step, value: isReady)
        .sensoryFeedback(.success, trigger: isReady) { _, ready in ready }
        .task { await build() }
    }

    private func build() async {
        do {
            try await Task.sleep(for: Self.buildTime)
        } catch {
            return
        }
        isReady = true
    }

    private func goalLine(_ goal: String?) -> String {
        switch goal {
        case "lose": "To lose steadily"
        case "maintain": "To stay where you are"
        case "gain": "To gain steadily"
        default: "Goal adjustment"
        }
    }
}
