import SwiftData
import SwiftUI

/// Runs the 22 onboarding steps. Each step reports its answer through `advance`; this view writes it
/// to `AppModel`, picks the next step (one branch: "No" to cramps skips the pain-relief offer) and
/// at the end saves the period dates and opens the app.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var state = OnboardingState()

    var body: some View {
        VStack(spacing: 0) {
            if state.step.showsHeader {
                OnboardingHeader(
                    progress: state.step.progress,
                    canGoBack: state.canGoBack,
                    skipTitle: state.step.skipTitle,
                    onBack: state.back,
                    onSkip: skip
                )
                .transition(.opacity)
                // Drawn above the step so a step's tinted band can run up behind it.
                .zIndex(1)
            }
            ZStack {
                stepView
                    .id(state.step)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .animation(Motion.screen, value: state.step)
        .background(Theme.background.ignoresSafeArea())
        .sensoryFeedback(.selection, trigger: state.step)
    }

    @ViewBuilder
    private var stepView: some View {
        switch state.step {
        case .splash:
            SplashStep(onDone: advance)
        case .welcome:
            WelcomeStep(onStart: advance)
        case .goal:
            GoalStep(onNext: advance)
        case .birthYear:
            BirthYearStep(onNext: advance)
        case .regular:
            YesNoStep(
                title: "Is your menstrual cycle regular?",
                subtitle: "Regular means your cycle length changes by less than 7 days.",
                pose: .planner, backdrop: Theme.violetSoft, allowsNotSure: true,
                selected: model.answer(AnswerKey.regular)
            ) { answer(AnswerKey.regular, $0) }
        case .unexpected:
            YesNoStep(
                title: "Does your period start unexpectedly?",
                pose: .surprised, backdrop: Theme.accentSoft, allowsNotSure: true,
                selected: model.answer(AnswerKey.unexpected)
            ) { answer(AnswerKey.unexpected, $0) }
        case .notifications:
            NotificationStep(onDone: advance)
        case .cramps:
            YesNoStep(
                title: "Have you ever had period cramps?",
                pose: .snuggle, backdrop: Theme.Phase.fertileSoft, allowsNotSure: true,
                selected: model.answer(AnswerKey.cramps)
            ) { answer(AnswerKey.cramps, $0) }
        case .painRelief:
            PainReliefStep(onNext: advance)
        case .pms:
            PMSStep(onNext: advance)
        case .birthControl:
            YesNoStep(
                title: "Are you on birth control?",
                subtitle: "If you are, we hide the chance of getting pregnant. You can change this later.",
                pose: .care, backdrop: Theme.accentSoft, allowsNotSure: false,
                selected: model.answer(AnswerKey.birthControl)
            ) { answer(AnswerKey.birthControl, $0) }
        case .weCanHelp:
            WeCanHelpStep(onNext: advance)
        case .building:
            BuildingStep(onDone: advance)
        case .ready:
            ReadyStep(onNext: advance)
        case .theme:
            ThemeStep(onNext: advance)
        case .buddy:
            BuddyStep(onNext: advance)
        case .display:
            DisplayStep(onNext: advance)
        case .paywall:
            PaywallView(entry: nil, onClose: advance)
                .onChange(of: model.entitled) { _, entitled in
                    guard entitled else { return }
                    state.justPurchased = true
                    advance()
                }
        case .periodLength:
            NumberWheelStep(
                title: "How long does your period usually last?",
                range: 2...10, unit: "days", value: model.periodLength,
                banner: state.justPurchased ? "You're all set. Your free trial has started." : nil
            ) { value in
                if let value { model.periodLength = value }
                advance()
            }
        case .cycleLength:
            NumberWheelStep(
                title: "How long does your cycle usually last?",
                subtitle: "From the first day of one period to the day before the next.",
                range: 20...45, unit: "days", value: model.cycleLength
            ) { value in
                if let value { model.cycleLength = value }
                advance()
            }
        case .lastPeriod:
            PeriodDatesStep(
                title: "Tap on the dates of your last period",
                months: 2, days: $state.periodDays, primaryTitle: "Next",
                onPrimary: advance, onNotSure: finish
            )
        case .morePeriods:
            PeriodDatesStep(
                title: "Log more periods for better predictions",
                months: 4, days: $state.periodDays, primaryTitle: "Done",
                onPrimary: finish, onNotSure: finish
            )
        }
    }

    private func answer(_ key: String, _ value: String) {
        model.setAnswer(value, for: key)
        advance()
    }

    private func advance() {
        guard let next = state.next(after: state.step, model: model) else {
            finish()
            return
        }
        state.go(to: next)
    }

    /// Skip leaves the answer empty and moves on. On the date steps it finishes.
    private func skip() {
        switch state.step {
        case .lastPeriod, .morePeriods: finish()
        default: advance()
        }
    }

    private func finish() {
        if !state.periodDays.isEmpty {
            DayLogs.setPeriodDays(state.periodDays, in: context)
        }
        model.onboardingDone = true
    }
}
