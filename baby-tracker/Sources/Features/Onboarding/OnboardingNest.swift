import SwiftUI

/// The nest at the top of onboarding with the back button beside it. Large on the first and last screen,
/// small and part-woven during the questions.
struct OnboardingNest: View {
    let draft: OnboardingDraft
    let height: CGFloat
    let back: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 0 on first launch; the nest then weaves itself round once.
    @State private var started = false

    var body: some View {
        NestDial(woven: started ? draft.step.woven : 0, showsGhost: draft.step.isQuestion)
            .background {
                NestBowl(scene: scene)
                    .scaleEffect(NestDial.bowl + 0.03)
            }
            .frame(maxWidth: 300)
            .padding(.vertical, height < 110 ? Theme.Spacing.xxs : Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay(alignment: .topLeading) {
                Button(action: back) {
                    HeaderButton(symbol: "chevron.left")
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Back")
                .opacity(draft.step.isQuestion ? 1 : 0)
                .disabled(!draft.step.isQuestion)
                .padding(.horizontal, Theme.Spacing.gutter - 3)
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(draft.step.isQuestion ? "Question \(draft.step.rawValue) of 7" : "")
            .onAppear {
                withAnimation(Motion.reduced(Motion.nest, reduceMotion: reduceMotion)) { started = true }
            }
    }

    /// The egg waits on the first screens and leaves while the nest is made. The parent's bird comes with
    /// the question about them, and at the end the one the nest is for sits in it.
    private var scene: NestStatus.Scene? {
        switch draft.step {
        case .welcome: started ? .egg : nil
        case .arrival: .egg
        case .postpartum: .parent
        case .letter: draft.isBorn ? .awake : .egg
        default: nil
        }
    }
}
