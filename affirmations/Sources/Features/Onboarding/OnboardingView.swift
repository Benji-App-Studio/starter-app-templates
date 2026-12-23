import SwiftUI

/// One screen for the whole flow. The header and the button stay put; the step in between fades
/// out while the next one rises in. Nothing is pushed onto a stack.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(FeedSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var isAsking = false
    /// Counts answers picked, for the selection haptic.
    @State private var picks = 0

    private let steps = OnboardingConfig.steps
    private var step: OnboardingStep { steps[index] }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingHeader(showsBack: index > 0, showsSkip: step.canSkip, onBack: back, onSkip: skip)
                .padding(.horizontal, Theme.Spacing.xs)

            ZStack {
                stepView
                    .id(step.id)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if let buttonTitle {
                PrimaryButton(title: buttonTitle, isLoading: isAsking, isEnabled: canContinue, action: primaryAction)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.sm)
                    .padding(.bottom, Theme.Spacing.md)
            }
        }
        .background(Backdrop())
        .sensoryFeedback(.selection, trigger: picks)
    }

    @ViewBuilder private var stepView: some View {
        @Bindable var model = model
        switch step.kind {
        case .welcome:
            WelcomeStep()
        case .single(let key):
            ChoiceStep(step: step, name: model.profile.trimmedName, selected: Set([model.profile[single: key]].compactMap { $0 })) { option in
                pickSingle(option, key: key)
            }
        case .multi(let key, _):
            ChoiceStep(step: step, name: model.profile.trimmedName, selected: Set(model.profile[multi: key])) { option in
                toggle(option, key: key)
            }
        case .name:
            NameStep(step: step, name: $model.profile.name, onSubmit: primaryAction)
        case .benefits:
            BenefitsStep(step: step)
        case .reminders:
            ReminderStep(step: step)
        case .icon:
            IconStep(step: step)
        case .theme:
            ThemeStep(step: step)
        case .library:
            LibraryStep(step: step)
        case .goals:
            GoalsStep(step: step, goals: $model.profile.goals)
        }
    }

    /// Single-choice steps have no button: picking an answer moves on.
    private var buttonTitle: String? {
        switch step.kind {
        case .welcome: "Get started"
        case .single: nil
        case .benefits: "Got it"
        case .reminders: "Allow and save"
        case .goals: "Save goals"
        default: "Continue"
        }
    }

    private var canContinue: Bool {
        switch step.kind {
        case .multi(let key, let minimum): model.profile[multi: key].count >= minimum
        case .name: model.profile.hasName
        case .goals: !model.profile.goals.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        default: true
        }
    }

    private func pickSingle(_ option: OnboardingOption, key: String) {
        model.profile[single: key] = option.id
        // Someone new to affirmations starts with fewer reminders; a regular gets more.
        if key == "familiarity" { settings.state.reminders.count = model.profile.suggestedReminderCount }
        picks += 1
        let from = index
        Task {
            try? await Task.sleep(for: Motion.answerHold)
            // A fast double tap, or Back, must not advance twice.
            if index == from { advance() }
        }
    }

    private func toggle(_ option: OnboardingOption, key: String) {
        var chosen = model.profile[multi: key]
        if let position = chosen.firstIndex(of: option.id) {
            chosen.remove(at: position)
        } else {
            chosen.append(option.id)
        }
        model.profile[multi: key] = chosen
        picks += 1
    }

    private func primaryAction() {
        guard canContinue, !isAsking else { return }
        if case .reminders = step.kind {
            isAsking = true
            Task {
                // The system prompt is the next step. Whatever the answer, the flow goes on.
                let permission = await Reminders.requestPermission()
                settings.state.reminders.isOn = permission == .granted
                isAsking = false
                advance()
            }
            return
        }
        if case .name = step.kind { model.profile.name = model.profile.trimmedName }
        advance()
    }

    /// Skip clears the step's answer, so a skipped question is not half answered.
    private func skip() {
        switch step.kind {
        case .single(let key): model.profile[single: key] = nil
        case .multi(let key, _): model.profile[multi: key] = []
        case .name: model.profile.name = ""
        case .goals: model.profile.goals = ""
        default: break
        }
        advance()
    }

    private func advance() {
        if index == steps.count - 1 {
            finish()
        } else {
            withAnimation(Motion.screen) { index += 1 }
        }
    }

    private func back() {
        guard index > 0 else { return }
        withAnimation(Motion.screen) { index -= 1 }
    }

    private func finish() {
        model.onboardingDone = true
    }
}

private struct OnboardingHeader: View {
    let showsBack: Bool
    let showsSkip: Bool
    let onBack: () -> Void
    let onSkip: () -> Void

    var body: some View {
        HStack {
            Button("Back", systemImage: "chevron.left", action: onBack)
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .opacity(showsBack ? 1 : 0)
                .disabled(!showsBack)
                .accessibilityHidden(!showsBack)
            Spacer()
            Button("Skip", action: onSkip)
                .font(Theme.Typeface.body.weight(.medium))
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
                .opacity(showsSkip ? 1 : 0)
                .disabled(!showsSkip)
                .accessibilityHidden(!showsSkip)
        }
        .foregroundStyle(Theme.ink)
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: showsSkip)
        .animation(Motion.quick, value: showsBack)
    }
}
