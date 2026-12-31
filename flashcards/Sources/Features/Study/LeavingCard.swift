import SwiftUI

/// A graded card on its way: it flies to the learned pile, or is drawn out to the side and slid back
/// under the stack.
struct LeavingCard: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let card: StudyTable.Leaving
    let size: CGSize
    /// The learned pile, measured from the middle of the stack.
    let pile: CGSize
    let onLeft: () -> Void
    @State private var offset: CGSize
    @State private var angle: Double
    @State private var scale: CGFloat = 1
    @State private var isUnder = false
    @State private var isGone = false

    init(card: StudyTable.Leaving, size: CGSize, pile: CGSize, onLeft: @escaping () -> Void) {
        self.card = card
        self.size = size
        self.pile = pile
        self.onLeft = onLeft
        _offset = State(initialValue: card.start)
        _angle = State(initialValue: StudyStack.angle(dragged: card.start.width))
    }

    var body: some View {
        StudyCard(content: card.content, appearance: card.appearance, isTurned: card.isTurned,
                  stamp: grade, stampStrength: 1)
            .frame(width: size.width, height: size.height)
            .scaleEffect(scale)
            .rotationEffect(.degrees(angle), anchor: .center)
            .offset(offset)
            .opacity(isGone ? 0 : 1)
            .zIndex(isUnder ? -10 : 10)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task { await leave() }
    }

    private var grade: Grade? {
        switch card.way {
        case .pile: .gotIt
        case .under: .notQuite
        case .next, .away: nil
        }
    }

    private func leave() async {
        guard !reduceMotion else {
            await animate(Motion.fade) { isGone = true }
            return onLeft()
        }
        switch card.way {
        case .pile:
            // Up and across run on different curves, so the card flies in an arc.
            withAnimation(Motion.toPileAcross) { offset.width = pile.width }
            await animate(Motion.toPile) {
                offset.height = pile.height
                angle = 16
                scale = 0.09
            }
        case .under, .next:
            await animate(Motion.drawOut) {
                offset = CGSize(width: -size.width * 0.98, height: card.start.height * 0.4)
                angle = -8
            }
            isUnder = true
            await animate(Motion.slideUnder) {
                offset = StudyStack.offset(at: 2)
                angle = StudyStack.angle(at: 2)
            }
        case .away:
            await animate(Motion.toPile) {
                offset = CGSize(width: size.width * 0.5, height: -size.height * 1.9)
                angle = 12
            }
        }
        onLeft()
    }

    private func animate(_ animation: Animation, _ change: () -> Void) async {
        await withCheckedContinuation { done in
            withAnimation(animation, completionCriteria: .logicallyComplete) { change() } completion: { done.resume() }
        }
    }
}
