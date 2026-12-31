import SwiftUI

/// "Your BMI is 24.5, which is healthy", updating as the weight ruler moves.
struct BMICard: View {
    let weightKg: Double
    let heightCm: Double

    var body: some View {
        let bmi = NutritionMath.bmi(weightKg: weightKg, heightCm: heightCm)
        let text = bmi.formatted(.number.precision(.fractionLength(1)))
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Label {
                Text(OnboardingConfig.bmiLine(text, NutritionMath.bmiLabel(bmi)))
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                    .animation(Motion.quick, value: text)
            } icon: {
                Image(systemName: "info.circle")
                    .foregroundStyle(Theme.muted)
            }
            Text(OnboardingConfig.bmiDetail)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.md)
        .cardBackground()
        .accessibilityElement(children: .combine)
    }
}
