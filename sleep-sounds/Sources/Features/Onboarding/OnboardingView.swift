import SwiftUI

/// The onboarding pager on the night sky. Info pages move on with the round arrow, single answers
/// move on when tapped, multi answers and the ruler with Continue. Questions can be skipped.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(Mixer.self) private var mixer
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var notice: Notice?
    @State private var isAdvancing = false

    private var steps: [OnboardingStep] { OnboardingConfig.steps }
    private var step: OnboardingStep { steps[index] }

    var body: some View {
        ZStack {
            NightBackdrop()
            // A fresh scroll view per page, so each page opens at its top.
            ScrollView {
                page
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.md)
                    .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .id(step.id)
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        .safeAreaInset(edge: .top, spacing: 0) { topBar }
        .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
        .animation(Motion.step, value: index)
        .noticeAlert($notice)
    }

    // MARK: Pages

    @ViewBuilder private var page: some View {
        switch step.kind {
        case .welcome: WelcomeStep(step: step)
        case .socialProof: SocialProofStep(step: step)
        case .beforeAfter: BeforeAfterStep(step: step)
        case .question(let question):
            QuestionStep(step: step, question: question, selected: model.choices(question.id)) { id in
                select(id, in: question)
            }
        case .reinforcement: ReinforcementStep(step: step)
        case .goalRuler: GoalRulerStep(step: step)
        case .fact: FactStep(step: step)
        case .feature(let slide): FeatureStep(step: step, slide: slide)
        case .loader: LoaderStep(step: step, onFinish: finish)
        }
    }

    // MARK: Bars

    private var topBar: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button("Back", systemImage: "chevron.left", action: back)
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onSky)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(PressStyle())
                .opacity(canGoBack ? 1 : 0)
                .disabled(!canGoBack)
                .accessibilityHidden(!canGoBack)
            Spacer(minLength: 0)
            Button(action: next) {
                Text("Skip").underline()
            }
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.onSky)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
                .buttonStyle(PressStyle())
                .opacity(step.isQuestion ? 1 : 0)
                .disabled(!step.isQuestion)
                .accessibilityHidden(!step.isQuestion)
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .skyHeaderBar()
    }

    @ViewBuilder private var bottomBar: some View {
        VStack(spacing: Theme.Spacing.xs) {
            switch step.kind {
            case .question(let question) where question.allowsMany:
                PrimaryButton(title: "Continue", isEnabled: !model.choices(question.id).isEmpty, action: next)
            case .goalRuler:
                PrimaryButton(title: "Continue", action: next)
            case .question, .loader:
                EmptyView()
            default:
                RoundArrowButton(action: next)
            }
            if case .welcome = step.kind {
                welcomeLinks
            }
        }
        // Full width even under the round arrow, so the sky behind the bar is not a box.
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.xs)
        .skyFooterFade()
    }

    private var welcomeLinks: some View {
        VStack(spacing: 0) {
            // Side by side when it fits; stacked at the largest sizes so no word is split.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.xxs) {
                    restoreNote.lineLimit(1).fixedSize()
                    restoreButton
                }
                VStack(spacing: 0) {
                    restoreNote.multilineTextAlignment(.center)
                    restoreButton
                }
            }
            HStack(spacing: Theme.Spacing.sm) {
                FooterLink(title: "Privacy Policy") { openURL(AppConfig.privacyURL) }
                Rectangle()
                    .fill(Theme.onSky.opacity(0.25))
                    .frame(width: Theme.Stroke.hairline, height: 14)
                    .accessibilityHidden(true)
                FooterLink(title: "Terms of Service") { openURL(AppConfig.termsURL) }
            }
        }
        .font(Theme.Typeface.caption)
        .buttonStyle(PressStyle())
    }

    private var restoreNote: some View {
        Text(OnboardingConfig.welcomeFootnote)
            .foregroundStyle(Theme.onSkySecondary)
    }

    private var restoreButton: some View {
        Button(action: restore) {
            Text(store.isWorking ? "Restoring…" : "Restore").underline()
        }
            .foregroundStyle(Theme.onSky)
            .fontWeight(.medium)
            .lineLimit(1)
            .fixedSize()
            .frame(minHeight: Theme.Size.tapTarget)
            .contentShape(.rect)
            .disabled(store.isWorking)
    }

    // MARK: Actions

    private var canGoBack: Bool {
        index > 0 && step.kind != .loader
    }

    private func select(_ id: String, in question: OnboardingQuestion) {
        if question.allowsMany {
            var picked = model.choices(question.id)
            if picked.contains(id) { picked.remove(id) } else { picked.insert(id) }
            model.answers[question.id] = picked.sorted().joined(separator: ",")
            return
        }
        model.answers[question.id] = id
        // A short beat so the selection is seen before the page changes.
        guard !isAdvancing else { return }
        isAdvancing = true
        Task {
            try? await Task.sleep(for: .milliseconds(350))
            isAdvancing = false
            next()
        }
    }

    private func next() {
        leaveFeaturePage()
        if index < steps.count - 1 {
            index += 1
        } else {
            finish()
        }
    }

    private func back() {
        leaveFeaturePage()
        index = max(0, index - 1)
    }

    /// The live rain on the sounds page stops when the page does, so the first mix starts clean.
    private func leaveFeaturePage() {
        guard step.kind == .feature(.sounds), mixer.hasSounds else { return }
        mixer.pause()
        mixer.load([], timerMinutes: nil)
    }

    private func finish() {
        model.onboardingDone = true
    }

    private func restore() {
        Task { notice = await store.restore() }
    }
}
