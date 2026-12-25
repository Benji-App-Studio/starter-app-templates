import SwiftUI

/// What the exercise works, on the body map, and how to log it so it ranks.
struct ExerciseAboutPane: View {
    let info: ExerciseInfo

    private var loggingTip: String {
        switch RankStandard.of(info.id, muscle: info.muscle) {
        case .load:
            "Log each working set with the weight you lifted and the reps you finished. Your best set becomes an estimated one-rep max, and that, against your body weight, sets your rank."
        case .reps(let target):
            "Log the reps of each set; add weight only if you wear some. Your best set of reps sets your rank: \(target) clean reps is Diamond."
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.md) {
                ExerciseIcon(muscle: info.muscle, name: info.name, size: Theme.Size.exerciseIconLarge)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(info.muscle.rawValue)
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                    Text(info.isCustom ? "Your own exercise" : "From the \(AppConfig.name) library")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Theme.Spacing.md)
            .cardBackground()

            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Muscles worked")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                BodyMap { muscle in muscle == info.muscle ? Theme.accent : Theme.bodyBase }
                    .frame(maxWidth: .infinity)
                HStack(spacing: Theme.Spacing.xs) {
                    Circle()
                        .fill(Theme.accent)
                        .frame(width: Theme.Size.swatch, height: Theme.Size.swatch)
                        .accessibilityHidden(true)
                    Text("Main muscle group: \(info.muscle.rawValue)")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            .padding(Theme.Spacing.md)
            .cardBackground()

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Label("How to log it", systemImage: "lightbulb.fill")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text(loggingTip)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardBackground()
        }
    }
}
