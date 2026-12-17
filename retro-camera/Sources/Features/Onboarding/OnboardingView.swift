import SwiftUI

/// Seven steps over full-bleed photos. The back chevron, the button and the progress dashes under
/// it never move; the picture and the words change in place. The last three steps have two
/// states: first "Try" (outlined), then the result and "Continue" (filled).
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var step = OnboardingStep.simple
    @State private var tried: Set<OnboardingStep> = []
    @State private var isPeeking = false

    private var isTried: Bool { tried.contains(step) }
    private var needsTry: Bool { step.tryLabel != nil && !isTried }
    private var isLast: Bool { step == OnboardingStep.allCases.last }

    private var buttonTitle: String {
        if needsTry { return step.tryLabel ?? "Continue" }
        return isLast ? "Get started" : "Continue"
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            OnboardingArt(step: step, isTried: isTried, isPeeking: isPeeking)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(.rect)
                .onLongPressGesture(minimumDuration: 0.12, perform: {}, onPressingChanged: { pressing in
                    isPeeking = pressing && isTried
                })
                .id(step)
                .transition(.opacity)
            words
                .id(step)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            PrimaryButton(title: buttonTitle, style: needsTry ? .outline : .accent, action: advance)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xl)
            dashes
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xs)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .background {
            OnboardingBackdrop(step: step, isTried: isTried, isPeeking: isPeeking)
                .id(step)
                .transition(.opacity)
                .ignoresSafeArea()
        }
        .background(Theme.Darkroom.background)
        .animation(Motion.step, value: step)
        .animation(Motion.step, value: isTried)
        .environment(\.colorScheme, .dark)
        .sensoryFeedback(.selection, trigger: step)
        .sensoryFeedback(.success, trigger: tried.count)
    }

    private var header: some View {
        HStack {
            Button(action: back) {
                Image(systemName: "chevron.left")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.Darkroom.paper)
                    .frame(width: 36, height: 36)
                    .background(.black.opacity(0.3), in: .circle)
                    .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                    .contentShape(.circle)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")
            .opacity(step == .simple ? 0 : 1)
            .disabled(step == .simple)
            .accessibilityHidden(step == .simple)
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }

    private var words: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text(isTried ? (step.triedTitle ?? step.title) : step.title)
                .font(Theme.Typeface.hero)
                .foregroundStyle(Theme.Darkroom.paper)
                .accessibilityAddTraits(.isHeader)
            Text(isTried ? (step.triedBody ?? step.line) : step.line)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.Darkroom.paper.opacity(0.82))
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .contentTransition(.opacity)
        .frame(maxWidth: 520)
        .padding(.horizontal, Theme.Spacing.xl)
    }

    private var dashes: some View {
        HStack(spacing: 6) {
            ForEach(OnboardingStep.allCases) { item in
                Capsule()
                    .fill(Theme.Darkroom.paper.opacity(item == step ? 1 : 0.3))
                    .frame(width: item == step ? 28 : 18, height: 3)
            }
        }
        .frame(height: Theme.Spacing.md)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(step.rawValue + 1) of \(OnboardingStep.allCases.count)")
    }

    private func advance() {
        if needsTry {
            tried.insert(step)
            return
        }
        isPeeking = false
        if let next = OnboardingStep(rawValue: step.rawValue + 1) {
            step = next
        } else {
            model.onboardingDone = true
        }
    }

    private func back() {
        isPeeking = false
        if let previous = OnboardingStep(rawValue: step.rawValue - 1) {
            step = previous
        }
    }
}
