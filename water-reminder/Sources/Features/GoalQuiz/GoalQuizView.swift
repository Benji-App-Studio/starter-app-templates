import SwiftData
import SwiftUI

/// The goal quiz on its blue page. It starts with the common goal and CALCULATE YOUR GOAL, asks four
/// questions in sheets, then shows the recommendation with the answers as cards to change, Custom goal,
/// and DONE. Used in onboarding and from Settings.
struct GoalQuizView: View {
    var startsAtSummary = false
    let onFinish: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.modelContext) private var context
    @State private var answers = GoalAnswers()
    @State private var custom: Int?
    @State private var showsSummary = false
    @State private var launch: QuizLaunch?
    @State private var editsCustom = false
    @State private var loaded = false

    private var recommended: Int { GoalMath.recommendedGoalMl(answers) }
    private var goal: Int { custom ?? (showsSummary ? recommended : GoalMath.commonGoalMl) }

    var body: some View {
        @Bindable var settings = settings
        ZStack {
            Theme.quizPage.ignoresSafeArea()
            DriftingShapes(moving: settings.animations && !reduceMotion).ignoresSafeArea()
            VStack(spacing: Theme.Spacing.lg) {
                Spacer(minLength: Theme.Spacing.md)
                Text(showsSummary ? "Your daily goal" : "Let's find your\ndaily goal")
                    .font(Theme.Typeface.display)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.onQuiz)
                    .minimumScaleFactor(Theme.Scale.hero)
                    .contentTransition(.opacity)
                goalBadge
                if showsSummary { summary.transition(Motion.stepTransition(reduceMotion: reduceMotion)) }
                Spacer(minLength: Theme.Spacing.md)
                actions
                Text("Your answers stay on this phone")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.onQuiz.opacity(0.75))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.sm)
            .animation(Motion.step, value: showsSummary)
        }
        .sheet(item: $launch) { launch in
            QuizSheet(answers: $answers, weightUnit: $settings.weightUnit, start: launch.start,
                      singleStep: launch.singleStep, hapticsOn: settings.haptics) {
                self.launch = nil
                if !launch.singleStep { custom = nil }
                showsSummary = answers.isComplete
            }
        }
        .sheet(isPresented: $editsCustom) {
            CustomGoalSheet(initialMl: goal, unit: settings.unit) { custom = $0 }
        }
        .haptic(.success, trigger: showsSummary, enabled: settings.haptics) { _, new in new }
        .onAppear {
            guard !loaded else { return }
            loaded = true
            answers = model.goalAnswers
            custom = settings.customGoalMl
            showsSummary = startsAtSummary && answers.isComplete
        }
    }

    private var goalBadge: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text(showsSummary ? (custom == nil ? "Recommended for you" : "Custom goal") : "Typical goal")
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(Theme.secondary)
            Text(Volume.amount(goal, in: settings.unit))
                .font(Theme.Typeface.numeralHero)
                .foregroundStyle(Theme.accentInk)
                .contentTransition(.numericText(value: Double(goal)))
                .animation(Motion.fill, value: goal)
        }
        .padding(.vertical, Theme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }

    private var summary: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
            SummaryCard(label: "Sex", value: answers.sex?.title ?? "–", symbol: answers.sex?.symbol ?? "person") {
                launch = QuizLaunch(start: .sex, singleStep: true)
            }
            SummaryCard(label: "Weight", value: weightText, symbol: "scalemass") {
                launch = QuizLaunch(start: .weight, singleStep: true)
            }
            SummaryCard(label: "Activity", value: answers.activity?.title ?? "–", symbol: answers.activity?.symbol ?? "figure.walk") {
                launch = QuizLaunch(start: .activity, singleStep: true)
            }
            SummaryCard(label: "Weather", value: answers.weather?.title ?? "–", symbol: answers.weather?.symbol ?? "cloud.sun") {
                launch = QuizLaunch(start: .weather, singleStep: true)
            }
        }
    }

    private var weightText: String {
        guard let kg = answers.weightKg else { return "–" }
        return settings.weightUnit == .kg ? "\(kg) kg" : "\(GoalMath.lbs(fromKg: kg)) lbs"
    }

    @ViewBuilder private var actions: some View {
        if showsSummary {
            HStack {
                TextAction(title: custom == nil ? "CUSTOM GOAL" : "USE RECOMMENDED", color: Theme.onQuiz) {
                    if custom == nil { editsCustom = true } else { custom = nil }
                }
            }
            PillButton(title: "DONE", tint: Theme.card, foreground: Theme.ink, expands: true, action: save)
        } else {
            PillButton(title: "WORK OUT MY GOAL", tint: Theme.card, foreground: Theme.ink, expands: true) {
                launch = QuizLaunch(start: .sex, singleStep: false)
            }
            TextAction(title: "USE THE TYPICAL GOAL", color: Theme.onQuiz, action: save)
        }
    }

    private func save() {
        model.goalAnswers = answers
        settings.customGoalMl = custom
        DrinkLog.record(goalMl: settings.goalMl(answers: model.answers), on: DayKey.key(), context: context)
        try? context.save()
        onFinish()
    }
}
