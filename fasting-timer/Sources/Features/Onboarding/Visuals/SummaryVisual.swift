import SwiftUI

/// "Personal summary based on your answers": BMI with its band, goal, level, activity and notes.
struct SummaryVisual: View {
    let profile: Profile
    @Environment(AppModel.self) private var model

    private var bmi: Double { BodyMath.bmi(weightKg: profile.startWeightKg, heightCm: profile.heightCm) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Body Mass Index").font(Theme.Typeface.callout).foregroundStyle(Theme.muted)
                    Spacer()
                    Text(BodyMath.bmiBand(bmi).title).font(Theme.Typeface.badge).foregroundStyle(Theme.ink)
                }
                Text(bmi.formatted(.number.precision(.fractionLength(1))))
                    .font(Theme.Typeface.bigNumber)
                    .foregroundStyle(Theme.ink)
                BMIScale(bmi: bmi)
            }
            Divider()
            row("target", "Goal weight", Units.weight(profile.targetKg, metric: profile.usesMetric))
            row("chart.bar", "Level", title(for: "level", in: profile.level))
            row("figure.walk", "Activity", title(for: "activity", in: profile.activity))
            row("heart.text.square", "Keep in mind", concerns)
            if profile.isPregnantOrNursing {
                Label("Check with your doctor before you start fasting. Your plan starts with gentle 12-hour fasts.", systemImage: "info.circle")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .padding(Theme.Spacing.sm)
                    .background(Theme.apricotSoft, in: .rect(cornerRadius: Theme.Radius.small))
            }
        }
        .card(padding: Theme.Spacing.lg)
    }

    private var concerns: String {
        let picked = model.choices("concerns").subtracting(["none"])
        guard !picked.isEmpty else { return "Nothing" }
        return picked.compactMap { title(for: "concerns", in: $0) }.sorted().joined(separator: ", ")
    }

    private func title(for stepID: String, in optionID: String) -> String {
        guard let step = OnboardingConfig.steps.first(where: { $0.id == stepID }) else { return optionID }
        switch step.kind {
        case .single(let options), .multi(let options):
            return options.first { $0.id == optionID }?.title ?? optionID
        default:
            return optionID
        }
    }

    private func row(_ symbol: String, _ label: String, _ value: String) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.icon)
            Text(label).font(Theme.Typeface.callout).foregroundStyle(Theme.muted)
            Spacer(minLength: Theme.Spacing.xs)
            Text(value)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }
}
