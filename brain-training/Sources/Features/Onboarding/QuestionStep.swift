import SwiftUI

/// A question after the welcome: single choice moves on by itself, multi choice and the age wheel
/// use Continue.
struct QuestionStep: View {
    let step: OnboardingStep
    let onNext: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var wheel = "25-34"
    @State private var advancing = false

    var body: some View {
        StepScaffold(title: step.title, subtitle: subtitle, centered: true, hasFooter: step.kind != .single) {
            switch step.kind {
            case .single, .multi:
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(step.options) { option in
                        OptionRow(option: option, isSelected: isSelected(option), isMulti: step.kind == .multi) {
                            select(option)
                        }
                    }
                }
            case .wheel:
                VStack(spacing: Theme.Spacing.lg) {
                    // At accessibility sizes the title takes the room Pip had, so the wheel stays clear of the button.
                    if !typeSize.isAccessibilitySize {
                        Mascot(pose: .think, size: Theme.Size.stepArt)
                            .padding(.top, Theme.Spacing.lg)
                    }
                    Picker(step.title, selection: $wheel) {
                        ForEach(step.options) { option in
                            Text(option.title).tag(option.id)
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("age-wheel")
                }
            }
        } footer: {
            if step.kind != .single {
                PrimaryButton(title: "Continue", isEnabled: canContinue) {
                    if step.kind == .wheel { model.setAnswer(wheel, for: step.id) }
                    onNext()
                }
                .accessibilityIdentifier("onboarding-continue")
            }
        }
        .onAppear {
            if step.kind == .wheel, let saved = model.answer(step.id) { wheel = saved }
            advancing = false
        }
    }

    /// The step's own line, or the reference's "pick one / pick all" hint.
    private var subtitle: String? {
        if let own = step.subtitle { return own }
        switch step.kind {
        case .single: return OnboardingConfig.singleHint
        case .multi: return OnboardingConfig.multiHint
        case .wheel: return OnboardingConfig.wheelHint
        }
    }

    private var canContinue: Bool {
        step.kind == .wheel || !model.choices(step.id).isEmpty
    }

    private func isSelected(_ option: OnboardingOption) -> Bool {
        step.kind == .multi ? model.choices(step.id).contains(option.id) : model.answer(step.id) == option.id
    }

    private func select(_ option: OnboardingOption) {
        if step.kind == .multi {
            var picked = model.choices(step.id)
            if picked.contains(option.id) { picked.remove(option.id) } else { picked.insert(option.id) }
            model.setAnswer(picked.isEmpty ? nil : picked.sorted().joined(separator: ","), for: step.id)
            return
        }
        guard !advancing else { return }
        advancing = true
        model.setAnswer(option.id, for: step.id)
        Task {
            try? await Task.sleep(for: .milliseconds(250))
            onNext()
        }
    }
}
