import SwiftData
import SwiftUI

/// Welcome, seven short questions and a letter. The nest and the buttons stay on screen; only the words
/// between them change. The nest is woven further round with every answer.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var draft = OnboardingDraft()
    @State private var keyboardIsUp = false

    var body: some View {
        GeometryReader { proxy in
            VStack(spacing: 0) {
                OnboardingNest(draft: draft, height: nestHeight(in: proxy.size.height)) { move { draft.goBack(model: model) } }
                ZStack(alignment: .top) {
                    OnboardingPage(draft: draft)
                        .id(draft.step)
                        .transition(StepSwap(forward: draft.movesOn))
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .overlay(alignment: .top) { PageEdge() }
                OnboardingFooter(draft: draft) { move { draft.goOn(model: model) } }
            }
        }
        .background(Theme.background)
        .animation(Motion.reduced(Motion.onboarding, reduceMotion: reduceMotion), value: draft.step)
        .animation(Motion.card, value: keyboardIsUp)
        .sensoryFeedback(.impact(weight: .light), trigger: draft.step)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in keyboardIsUp = true }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in keyboardIsUp = false }
    }

    private func nestHeight(in height: CGFloat) -> CGFloat {
        switch draft.step {
        case .welcome: min(height * 0.5, 400)
        case .arrival, .postpartum: min(height * 0.42, 300)
        case .letter: min(height * 0.32, 250)
        default: keyboardIsUp ? 56 : 104
        }
    }

    /// The keyboard goes first, so the pages do not swap while the screen is still changing height.
    private func move(_ step: () -> Void) {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        step()
    }
}
