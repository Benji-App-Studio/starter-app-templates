import SwiftUI

/// One screen for every onboarding step: the header and the button stay put while the step in the
/// middle fades and rises in place. `part` is the stretch before the paywall or the one after it.
struct OnboardingView: View {
    let part: OnboardingStep.Part
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: OnboardingStep
    @State private var welcomePage = 0
    @State private var isWorking = false

    init(part: OnboardingStep.Part) {
        self.part = part
        _step = State(initialValue: OnboardingStep.steps(in: part)[0])
    }

    private var steps: [OnboardingStep] { OnboardingStep.steps(in: part) }

    var body: some View {
        VStack(spacing: 0) {
            if step != .welcome {
                OnboardingHeader(position: step.rawValue, canGoBack: step != steps.first && step != .building) {
                    go(by: -1)
                }
                .transition(.opacity)
            }
            ZStack {
                content
                    .id(step)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom) { buttons }
        .animation(Motion.step, value: step)
        .sensoryFeedback(.impact(weight: .light), trigger: step)
    }

    @ViewBuilder private var content: some View {
        switch step {
        case .welcome: WelcomeStep(page: $welcomePage)
        case .goal: GoalStep()
        case .partner: PartnerStep()
        case .level: LevelStep()
        case .limitations: LimitationsStep()
        case .days: DaysStep()
        case .reminder: ReminderTimeStep()
        case .notifications: NotificationsStep()
        case .name: NameStep { go(by: 1) }
        case .building: BuildingStep { go(by: 1) }
        case .health: HealthStep()
        case .ready: ReadyStep()
        }
    }

    @ViewBuilder private var buttons: some View {
        VStack(spacing: Theme.Spacing.xs) {
            switch step {
            case .welcome:
                PrimaryButton(title: "Get started") { go(by: 1) }
                finePrint
            case .notifications:
                PrimaryButton(title: "Turn on reminders", isLoading: isWorking) { enableReminders() }
                SecondaryButton(title: "Not now") {
                    model.reminderOn = false
                    go(by: 1)
                }
            case .name:
                PrimaryButton(title: "Continue", isEnabled: !model.name.trimmingCharacters(in: .whitespaces).isEmpty) {
                    go(by: 1)
                }
                SecondaryButton(title: "Skip") {
                    model.name = ""
                    go(by: 1)
                }
            case .building:
                EmptyView()
            case .ready:
                PrimaryButton(title: "Start training") {
                    model.onboardingDone = true
                    Task {
                        // Again now that the name is known, so reminders greet by name.
                        await Reminders.apply(isOn: model.reminderOn, weekdays: model.workoutDays, minutes: model.reminderMinutes,
                                              partner: model.partner, name: model.displayName)
                    }
                }
            default:
                PrimaryButton(title: "Continue") { go(by: 1) }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xs)
        .background(Theme.background)
    }

    /// Under the first button, as the reference has it: the terms the person accepts by going on.
    private var finePrint: some View {
        let terms = AppConfig.termsURL.absoluteString
        let privacy = AppConfig.privacyURL.absoluteString
        return Text(LocalizedStringKey("By continuing you accept our [Terms of Use](\(terms)) and [Privacy Policy](\(privacy))"))
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
            .tint(Theme.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, Theme.Spacing.xxs)
    }

    private func go(by delta: Int) {
        guard let index = steps.firstIndex(of: step) else { return }
        let next = index + delta
        if steps.indices.contains(next) {
            if steps[next] == .building, delta < 0 {
                step = .name
            } else {
                step = steps[next]
            }
        } else if delta > 0, part == .intro {
            model.planStart = Calendar.current.startOfDay(for: .now)
            model.introDone = true
        }
    }

    private func enableReminders() {
        isWorking = true
        Task {
            let permission = await Reminders.requestPermission()
            model.reminderOn = permission == .granted
            await Reminders.apply(isOn: model.reminderOn, weekdays: model.workoutDays, minutes: model.reminderMinutes,
                                  partner: model.partner, name: model.displayName)
            isWorking = false
            go(by: 1)
        }
    }
}
