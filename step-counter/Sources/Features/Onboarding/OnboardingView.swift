import SwiftUI

/// Nine pages: welcome, profile, motion access, body, main goal, daily goal, reminders, Apple Health, done.
/// Answers are written to `Profile` as they are chosen; the last page finishes onboarding.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(Profile.self) private var profile
    @Environment(ActivitySync.self) private var sync
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = OnboardingStepID.welcome
    @State private var isWorking = false
    @State private var goalChoice = GoalChoice.suggested
    @State private var customGoal = Profile.Defaults.stepGoal

    var body: some View {
        VStack(spacing: 0) {
            if step != .welcome {
                OnboardingHeader(step: step, back: goBack)
                    .transition(.opacity)
            }
            ZStack {
                page
                    .id(step)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxHeight: .infinity, alignment: .top)
        }
        .background(Theme.background)
        .overlay {
            if isWorking && (step == .motion || step == .reminders) {
                AllowHint()
                    .offset(y: Theme.Size.allowHintOffset)
                    .transition(.opacity)
            }
        }
        .safeAreaInset(edge: .bottom) { dock }
        .animation(Motion.gated(Motion.step, reduceMotion: reduceMotion), value: step)
        .sensoryFeedback(.impact(weight: .light), trigger: step)
    }

    @ViewBuilder private var page: some View {
        switch step {
        case .welcome: WelcomeStep()
        case .profile: ProfileStep()
        case .motion:
            PermissionStep(pose: .walk, title: "Turn on motion access",
                           detail: "To count your steps, Stridely reads Motion & Fitness on this phone.",
                           points: [("shoeprints.fill", "Steps, distance and floors, counted all day"),
                                    ("battery.100", "Uses the low-power motion chip, not GPS"),
                                    ("lock", "Nothing leaves your phone")])
        case .body: BodyStep()
        case .goal: GoalStep()
        case .stepGoal: StepGoalStep(choice: $goalChoice, customGoal: $customGoal)
        case .reminders:
            PermissionStep(pose: .flag, title: "Turn on reminders",
                           detail: "A gentle nudge at the time you choose makes the daily goal much easier to keep.",
                           points: [("bell", "One reminder a day, never more"),
                                    ("clock", "Pick the time later in Settings"),
                                    ("moon", "Silent when you turn it off")])
        case .health:
            PermissionStep(pose: .wave, title: "Import from Apple Health",
                           detail: "Bring in steps from your watch and your past months, so your history starts full.",
                           points: [("heart.text.square", "Reads steps, walking distance and flights climbed"),
                                    ("arrow.triangle.2.circlepath", "Stays in step every time you open Stridely"),
                                    ("hand.raised", "Read only. Stridely writes nothing to Health")])
        case .done: DoneStep()
        }
    }

    private var dock: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            PrimaryButton(title: step.primaryTitle, isLoading: isWorking, isEnabled: canContinue) {
                Task { await primary() }
            }
            if let secondary = step.secondaryTitle {
                SecondaryButton(title: secondary, action: advance)
                    .disabled(isWorking)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xs)
        .background(Theme.background)
    }

    private var canContinue: Bool {
        switch step {
        case .profile: !profile.name.trimmingCharacters(in: .whitespaces).isEmpty
        case .goal: profile.mainGoal != nil
        default: true
        }
    }

    private func primary() async {
        isWorking = true
        defer { isWorking = false }
        switch step {
        case .motion:
            await sync.motion.requestAccess()
        case .stepGoal:
            if goalChoice == .custom { profile.stepGoal = customGoal }
        case .reminders:
            if await Reminders.requestPermission() {
                profile.reminderOn = true
                await Reminders.schedule(on: true, minuteOfDay: profile.reminderMinute)
            }
        case .health:
            profile.healthEnabled = await sync.health.requestAccess()
        case .done:
            model.onboardingDone = true
            return
        default:
            break
        }
        advance()
    }

    private func advance() {
        if let next = step.next { step = next }
    }

    private func goBack() {
        if let previous = step.previous { step = previous }
    }
}
