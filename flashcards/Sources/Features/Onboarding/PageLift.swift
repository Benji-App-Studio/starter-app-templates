import SwiftUI

/// How the pages of the onboarding come and go. The top page is lifted off to the side and the next one,
/// which lay askew under it, straightens. The welcome page has no card: the first card comes up from
/// below and covers it. Back is the same way in reverse. With Reduce Motion the pages only fade.
struct PageLift: Transition {
    let isForward: Bool
    /// The welcome page is one of the two.
    let isOpening: Bool
    let isWelcome: Bool
    let isReduced: Bool

    func body(content: Content, phase: TransitionPhase) -> some View {
        let isAway = !phase.isIdentity && !isReduced
        let isLifted = isAway && !isOpening && phase == (isForward ? .didDisappear : .willAppear)
        let isUnder = isAway && !isOpening && phase == (isForward ? .willAppear : .didDisappear)
        let isBelow = isOpening && !isWelcome && isAway
        content
            .rotationEffect(.degrees(isLifted ? -16 : isUnder ? StudyStack.angle(at: 1) : isBelow ? 5 : 0), anchor: .bottom)
            .visualEffect { effect, proxy in
                effect.offset(x: isLifted ? -proxy.size.width * 1.35 : 0,
                              y: isLifted ? -40 : isUnder ? 8 : isBelow ? proxy.size.height * 1.3 : isAway ? -50 : 0)
            }
            .animation(isReduced ? Motion.fade : nil) { $0.opacity(isReduced && !phase.isIdentity ? 0 : 1) }
    }
}
