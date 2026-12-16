import SwiftData
import SwiftUI

/// The goal quiz on its blue page under a wavy waterline, with Pip floating by. It starts with the
/// typical goal and WORK OUT MY GOAL, asks four questions in sheets, then shows the recommendation
/// with the answers as capsules to change, CUSTOM GOAL, and DONE in the corner. Used in onboarding
/// and from Settings.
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
    @State private var explains = false

    private var recommended: Int { GoalMath.recommendedGoalMl(answers) }
    private var goal: Int { custom ?? (showsSummary ? recommended : GoalMath.commonGoalMl) }

    var body: some View {
        @Bindable var settings = settings
        ZStack(alignment: .topTrailing) {
            ZStack {
                Theme.quizPage
                DriftingShapes(moving: settings.animations && !reduceMotion)
            }
            .clipShape(WaveEdge())
            .ignoresSafeArea(edges: .bottom)
            .padding(.top, Theme.Spacing.xxs)
            Image(decorative: "pip-fly")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.quizCharacter)
                .offset(x: Theme.Spacing.md, y: Theme.Size.pillButtonSmall + Theme.Spacing.lg)
                .accessibilityHidden(true)
            // Pip floats in the band above the content; the page scrolls once large text outgrows it.
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: Theme.Spacing.section) {
                        Spacer(minLength: Theme.Size.quizCharacter)
                        goalBadge
                        if showsSummary {
                            summary.transition(Motion.stepTransition(reduceMotion: reduceMotion))
                        }
                        actions
                        Spacer(minLength: Theme.Spacing.md)
                    }
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                    .padding(.horizontal, Theme.Spacing.gutter)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
            }
            .animation(Motion.step, value: showsSummary)
            if showsSummary {
                PillButton(title: "DONE", height: Theme.Size.pillButtonSmall, font: Theme.Typeface.label, action: save)
                    .fixedSize()
                    .padding(.trailing, Theme.Spacing.md)
                    .padding(.top, Theme.Spacing.xs)
                    .transition(.opacity)
            }
        }
        .background(Theme.background)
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
            Button { explains = true } label: {
                HStack(spacing: Theme.Spacing.xxs) {
                    Text(showsSummary ? (custom == nil ? "Recommended goal" : "Custom goal") : "Typical goal")
                    Image(systemName: "info.circle.fill")
                }
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onQuiz.opacity(0.6))
                .frame(minHeight: Theme.Size.hit)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("How the goal is worked out")
            .popover(isPresented: $explains) {
                Text("Worked out from your weight, how active you are and the weather. Drinks count by how much they hydrate, so coffee counts a little less than water.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .padding(Theme.Spacing.md)
                    .frame(idealWidth: 280)
                    .fixedSize(horizontal: false, vertical: true)
                    .presentationCompactAdaptation(.popover)
            }
            Text(Volume.amount(goal, in: settings.unit))
                .font(Theme.Typeface.numeralQuiz)
                .foregroundStyle(Theme.onQuiz)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.hero)
                .contentTransition(.numericText(value: Double(goal)))
                .animation(Motion.fill, value: goal)
            Text(showsSummary ? "Your daily goal" : "Let's work out yours")
                .font(Theme.Typeface.title2)
                .foregroundStyle(Theme.onQuiz)
                .multilineTextAlignment(.center)
                .contentTransition(.opacity)
        }
        .accessibilityElement(children: .combine)
    }

    private var summary: some View {
        VStack(spacing: Theme.Spacing.xxs) {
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
            TextAction(title: custom == nil ? "CUSTOM GOAL" : "USE RECOMMENDED", color: Theme.onQuiz.opacity(0.7)) {
                if custom == nil { editsCustom = true } else { custom = nil }
            }
        } else {
            VStack(spacing: Theme.Spacing.xs) {
                PillButton(title: "WORK OUT MY GOAL") {
                    launch = QuizLaunch(start: .sex, singleStep: false)
                }
                .frame(minWidth: Theme.Size.pillWidth + Theme.Spacing.section)
                TextAction(title: "USE THE TYPICAL GOAL", color: Theme.onQuiz.opacity(0.7), action: save)
            }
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
