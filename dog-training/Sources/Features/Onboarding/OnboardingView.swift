import SwiftUI

/// The quiz as one walk: Biscuit trots from the house to the park and home again, a little further with every
/// question, while the words change on the sheet under him. The header, the sheet and the button stand still.
/// Answers go straight into `AppModel.answers`.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var index = 0
    @State private var forward = true
    @State private var advances = 0
    /// Rises with every step, so the newest words always lie on top.
    @State private var turns = 0.0
    @State private var hasEntered = false
    @State private var gate = TurnGate()

    private let steps = OnboardingConfig.steps

    private var step: OnboardingStep { steps[index] }

    /// Where the walk is: the house, the park, the house again.
    private var place: Double {
        guard hasEntered else { return 0.16 }
        return 0.42 + 2.1 * Double(index) / Double(steps.count - 1)
    }

    var body: some View {
        GeometryReader { screen in
            let top = screen.safeAreaInsets.top
            let hasKeyboard = screen.safeAreaInsets.bottom > 120
            let stage = stageHeight(screen.size.height + (hasKeyboard ? screen.safeAreaInsets.bottom : 0), hasKeyboard: hasKeyboard)
            VStack(spacing: -Theme.Radius.sheet) {
                SceneStage(scenes: [.home, .park, .home], place: place, pose: step.pose, size: stage < 100 ? 0 : stage * step.dogPart)
                    .frame(height: top + stage + Theme.Radius.sheet)
                ZStack {
                    OnboardingStepView(step: step, dog: model.dog, onNext: next)
                        .zIndex(turns)
                        .transition(reduceMotion ? AnyTransition.opacity : AnyTransition(StepSwap(forward: forward)))
                        .id(step.id)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.background)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: Theme.Radius.sheet, topTrailingRadius: Theme.Radius.sheet))
            }
            .overlay(alignment: .top) {
                if let section = step.section {
                    OnboardingHeader(section: section, position: position(in: section), onBack: back)
                        .padding(.top, top)
                        .transition(Drawer(edge: .top))
                }
            }
            .ignoresSafeArea(edges: .top)
        }
        .background(Theme.background.ignoresSafeArea())
        .sensoryFeedback(.impact(weight: .light), trigger: advances)
        .onAppear { hasEntered = true }
    }

    private func stageHeight(_ height: CGFloat, hasKeyboard: Bool) -> CGFloat {
        if typeSize.isAccessibilitySize { return hasKeyboard ? 0 : min(height * 0.17, 130) }
        let isSmall = height < 700
        if hasKeyboard { return height * (isSmall ? 0.09 : 0.17) }
        return switch step.kind {
        case .welcome: height * (isSmall ? 0.42 : 0.52)
        case .interstitial(.almostReady), .interstitial(.progress): height * (isSmall ? 0.24 : 0.32)
        case .interstitial: height * (isSmall ? 0.42 : 0.54)
        case .loader: height * (isSmall ? 0.32 : 0.42)
        default: height * (isSmall ? 0.25 : 0.32)
        }
    }

    /// This question's place in its section and the section's length; the page that closes it is full.
    private func position(in section: OnboardingSection) -> (index: Int, count: Int) {
        let questions = steps.filter { $0.section == section && $0.isQuestion }
        let place = questions.firstIndex { $0.id == step.id }.map { $0 + 1 } ?? questions.count
        return (place, questions.count)
    }

    private func next() {
        guard gate.opens() else { return }
        guard index < steps.count - 1 else {
            model.onboardingDone = true
            return
        }
        advances += 1
        go(to: index + 1)
    }

    private func back() {
        guard index > 0 else { return }
        go(to: index - 1)
    }

    private func go(to next: Int) {
        forward = next > index
        turns += 1
        withAnimation(Motion.reduced(Motion.stage, reduceMotion: reduceMotion)) { index = next }
    }
}
