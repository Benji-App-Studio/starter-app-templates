import SwiftUI

/// Resting energy, a daily target and a macro split donut. All labelled as estimates.
struct NutritionReportVisual: View {
    let profile: Profile

    private var bmr: Int {
        Int(BodyMath.bmr(weightKg: profile.startWeightKg, heightCm: profile.heightCm, age: profile.age, gender: profile.gender).rounded())
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.sm) {
                figure("Resting energy", "\(bmr)", "kcal a day")
                figure("Daily target", "\(BodyMath.dailyTarget(profile: profile))", "kcal a day")
            }
            HStack(spacing: Theme.Spacing.lg) {
                DrawOnAppear { amount in
                    MacroDonut(shares: [0.5, 0.2, 0.3], colors: [Theme.apricot, Theme.accent, Theme.success], amount: amount)
                }
                .frame(width: 120, height: 120)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    LegendDot(color: Theme.apricot, title: "Carbs 50%")
                    LegendDot(color: Theme.accent, title: "Protein 20%")
                    LegendDot(color: Theme.success, title: "Fat 30%")
                }
                Spacer(minLength: 0)
            }
            .card(padding: Theme.Spacing.lg)
            Text("Estimates from a standard formula, not medical advice.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
        }
    }

    private func figure(_ title: String, _ value: String, _ unit: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
            Text(value).font(Theme.Typeface.stat).foregroundStyle(Theme.ink)
            Text(unit).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
