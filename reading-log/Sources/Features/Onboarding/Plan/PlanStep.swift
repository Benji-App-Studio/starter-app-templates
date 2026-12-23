import SwiftUI

/// The personal plan: what a year of this goal adds up to, the daily session, the schedule, the
/// level the reader is heading for, how the app helps with what they said gets in the way, and
/// one recommendation. Every line comes from the answers.
struct PlanStep: View {
    let onNext: () -> Void
    @Environment(AppModel.self) private var model

    private var obstacle: OnboardingOption? { option(for: "obstacle") }
    private var difficulty: OnboardingOption? { option(for: "difficulty") }
    private var level: OnboardingOption? { option(for: "level") }

    private var recommendation: (text: String, headline: String) {
        model.choices("goals").first.flatMap { OnboardingConfig.recommendations[$0] } ?? OnboardingConfig.defaultRecommendation
    }

    var body: some View {
        StepScaffold(spacing: Theme.Spacing.lg) {
            Mascot(pose: .chart, size: Theme.Size.stepArt)
            VStack(spacing: Theme.Spacing.xs) {
                Text(model.name.isEmpty ? "In a year from now..." : "Dear \(model.name), in a year from now...")
                    .font(Theme.Typeface.title2)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("Here's what you'll achieve with \(AppConfig.name)")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)

            BooksCurveCard(books: model.yearlyBooks)
            DailyTimeCard(minutes: model.dailyGoal)
            if let slot = model.reminders.first, !slot.weekdays.isEmpty {
                ScheduleCard(slot: slot)
            }
            if let level, let next = OnboardingConfig.nextLevel[level.id] {
                LevelCard(from: level.title, to: next)
            }
            if obstacle != nil || difficulty != nil {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text("\(AppConfig.name) will help you overcome")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                    if let obstacle, let help = OnboardingConfig.obstacleHelp[obstacle.id] {
                        OvercomeRow(title: obstacle.title, text: help.text, badge: help.badge, symbol: help.symbol)
                    }
                    if let difficulty, let help = OnboardingConfig.difficultyHelp[difficulty.id] {
                        OvercomeRow(title: difficulty.title, text: help.text, badge: help.badge, symbol: help.symbol)
                    }
                }
                .card(padding: Theme.Spacing.lg)
            }
            RecommendationCard(text: recommendation.text, headline: recommendation.headline)
        } footer: {
            PrimaryButton(title: "Continue", action: onNext)
        }
    }

    private func option(for stepID: String) -> OnboardingOption? {
        guard let answer = model.answer(stepID),
              let step = OnboardingConfig.steps.first(where: { $0.id == stepID }),
              case let .choice(options, _) = step.kind else { return nil }
        return options.first { $0.id == answer }
    }
}
