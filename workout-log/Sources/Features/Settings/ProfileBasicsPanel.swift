import SwiftUI

/// The body numbers the calorie target and the ranks start from: height, weight, target weight and the
/// goal. Weights step in the chosen unit and are written back in kilograms.
struct ProfileBasicsPanel: View {
    @Environment(AppModel.self) private var model
    @State private var goal = FitnessGoal.buildMuscle

    private static let heightRange = 120.0...230.0
    private static let weightRange = 30.0...300.0

    var body: some View {
        let profile = model.profile
        let units = model.units
        TablePanel {
            SettingsStepperRow(
                title: "Height",
                value: Int(profile.heightCm.rounded()).formatted(),
                unit: "cm",
                detail: "Used for your calorie target",
                canDecrease: profile.heightCm > Self.heightRange.lowerBound,
                canIncrease: profile.heightCm < Self.heightRange.upperBound,
                decrease: { setHeight(profile.heightCm - 1) },
                increase: { setHeight(profile.heightCm + 1) }
            )
            TableDivider()
            weightRow(title: "Weight", detail: "Your starting weight. A newer weigh-in in Profile takes over.",
                      kg: profile.weightKg, key: ProfileKey.weightKg, units: units)
            TableDivider()
            weightRow(title: "Target weight", detail: "Where your calorie plan is heading",
                      kg: profile.targetKg, key: ProfileKey.targetKg, units: units)
            TableDivider()
            HStack(spacing: Theme.Spacing.sm) {
                SettingsLabel(title: "Goal", symbol: "flag.checkered")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Picker("Goal", selection: $goal) {
                    ForEach(FitnessGoal.allCases, id: \.self) { goal in
                        Text(goal.title).tag(goal)
                    }
                }
                .pickerStyle(.menu)
                .tint(Theme.accent)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
        }
        .onAppear { goal = profile.goal }
        .onChange(of: goal) { _, new in
            guard new != model.profile.goal else { return }
            model.setAnswer(new.rawValue, for: ProfileKey.goal)
        }
        .sensoryFeedback(.selection, trigger: goal)
    }

    private func weightRow(title: String, detail: String, kg: Double, key: String, units: WeightUnit) -> some View {
        let step = units == .kg ? 0.5 : 1
        return SettingsStepperRow(
            title: title,
            value: Formats.weightValue(kg, units),
            unit: units.rawValue,
            detail: detail,
            canDecrease: kg > Self.weightRange.lowerBound,
            canIncrease: kg < Self.weightRange.upperBound,
            decrease: { setWeight(units.display(kg) - step, units: units, key: key) },
            increase: { setWeight(units.display(kg) + step, units: units, key: key) }
        )
    }

    private func setHeight(_ cm: Double) {
        let clamped = min(max(cm.rounded(), Self.heightRange.lowerBound), Self.heightRange.upperBound)
        model.setAnswer(String(clamped), for: ProfileKey.heightCm)
    }

    private func setWeight(_ display: Double, units: WeightUnit, key: String) {
        let kg = min(max(units.toKilograms(display), Self.weightRange.lowerBound), Self.weightRange.upperBound)
        model.setAnswer(String((kg * 100).rounded() / 100), for: key)
    }
}
