import SwiftUI

/// The first section: the ring with a believable part-way day around the suggested target.
struct WelcomeStep: View {
    let step: OnboardingStep

    @Environment(AppModel.self) private var model

    /// How far through a day the preview ring is.
    private static let previewRatio = 0.58

    var body: some View {
        let target = model.suggestedTarget
        let macros = TargetMath.macroTargets(calories: target)
        let preview = Totals(
            calories: Int(Double(target) * Self.previewRatio),
            protein: macros.protein * 0.7,
            carbs: macros.carbs * 0.5,
            fat: macros.fat * 0.62
        )

        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            CalorieRings(size: Theme.Size.welcomeRing, totals: preview, target: target, macroTargets: macros, reading: .target) {
                TargetReadout(target: target, ringSize: Theme.Size.welcomeRing)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, Theme.Spacing.md)
            StepHeading(title: step.title, message: step.body)
        }
    }
}
