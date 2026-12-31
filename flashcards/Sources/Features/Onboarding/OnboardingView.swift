import SwiftData
import SwiftUI

/// The onboarding is a stack of big cards. The bar on top and the button below stand still; the top card
/// is lifted off to show the next one.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @State private var flow: OnboardingFlow?

    var body: some View {
        ZStack {
            Theme.today.ignoresSafeArea()
            if let flow { OnboardingStack(flow: flow) }
        }
        .onAppear { if flow == nil { flow = OnboardingFlow(model: model) } }
    }
}

private struct OnboardingStack: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let flow: OnboardingFlow

    private var isOpening: Bool { flow.step == .welcome }
    private var isClosing: Bool { flow.step == .packing }

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            OnboardingHeader(progress: flow.progress, onBack: { flow.back() }, onSkip: flow.step == .reminder ? { flow.next() } : nil)
                .opacity(isOpening || isClosing ? 0 : 1)
                .animation(Motion.fade, value: flow.step)
                .allowsHitTesting(!isOpening && !isClosing)
                .accessibilityHidden(isOpening || isClosing)
            ZStack {
                papers
                page
                    .id(flow.step)
                    .zIndex(isOpening ? -200 : Double(-flow.index))
                    .transition(PageLift(isForward: flow.isForward, isOpening: flow.isLeavingWelcome, isWelcome: isOpening,
                                         isReduced: reduceMotion))
            }
            .padding(.horizontal, Theme.Spacing.md)
            OnboardingFooter(flow: flow)
                .padding(.horizontal, Theme.Spacing.md)
        }
        .padding(.bottom, Theme.Spacing.xs)
        .haptic(.impact(weight: .light), trigger: flow.step)
    }

    /// The pages still to come, as the edges of blank cards under the open one.
    private var papers: some View {
        ForEach(1..<3, id: \.self) { place in
            let isHidden = isOpening || flow.pagesLeft < place
            RoundedRectangle(cornerRadius: Theme.Radius.tray)
                .fill(Theme.surface)
                .overlay { RoundedRectangle(cornerRadius: Theme.Radius.tray).strokeBorder(Theme.hairline) }
                .rotationEffect(.degrees(StudyStack.angle(at: place) * 0.8))
                .offset(y: isHidden && !reduceMotion ? 1_000 : 4)
                .opacity(isHidden && reduceMotion ? 0 : 1)
                .zIndex(-100 - Double(place))
                .animation(Motion.reduced(Motion.deal(place), reduceMotion: reduceMotion), value: isOpening)
                .animation(Motion.reduced(Motion.moveUp, reduceMotion: reduceMotion), value: flow.pagesLeft < place)
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder private var page: some View {
        switch flow.step {
        case .welcome: WelcomeStep()
        case .goal: ChoiceStep(id: OnboardingConfig.goalID, title: "What do you want to remember?", options: OnboardingConfig.goals, next: flow.next)
        case .language: ChoiceStep(id: OnboardingConfig.languageID, title: "Which language?", options: OnboardingConfig.languages, next: flow.next)
        case .level: ChoiceStep(id: OnboardingConfig.levelID, title: "How well do you know it?", options: OnboardingConfig.levels, next: flow.next)
        case .pace: PaceStep()
        case .firstCard: FirstCardStep(flow: flow)
        case .boxes: BoxesStep(flow: flow)
        case .habits: HabitsStep(flow: flow)
        case .curve: CurveStep()
        case .science: ScienceStep()
        case .privacy: PrivacyStep()
        case .reminder: ReminderStep()
        case .packing: PackingStep(flow: flow)
        }
    }
}
