import SwiftUI

/// The cards of the session on the table: the top one to answer, two more under it, and the ones on
/// their way out. Tap the card to turn it. After the answer shows, drag it right or left to grade it.
struct StudyStack: View {
    let session: StudySession
    let table: StudyTable
    /// The learned pile, in the study screen's coordinates.
    let pile: CGPoint
    /// True while the person looks at the question again.
    let showsQuestion: Bool
    let onTap: () -> Void
    let onSpeak: () -> Void
    let onThrow: (Grade, CGSize) -> Void

    @GestureState(resetTransaction: Transaction(animation: Motion.settle)) private var drag = Drag()

    /// A drag belongs to one card. The next card must not start where the last one was let go.
    private struct Drag {
        var number = -1
        var translation = CGSize.zero
        var isAcross: Bool?
    }

    private static let throwDistance: CGFloat = 96

    /// The tilt of a card held near its bottom and pulled aside.
    static func angle(dragged width: CGFloat) -> Double { Double(width) / 24 }

    /// The cards under the top one lie a little askew, like a stack put down by hand.
    static func angle(at position: Int) -> Double { [0, 1.7, -1.5][min(position, 2)] }
    static func offset(at position: Int) -> CGSize { CGSize(width: 0, height: CGFloat(min(position, 2)) * 8) }

    var body: some View {
        GeometryReader { proxy in
            let size = CGSize(width: proxy.size.width, height: max(120, min(proxy.size.height - 24, proxy.size.width * 1.36)))
            let frame = proxy.frame(in: .named(StudyView.space))
            let toPile = CGSize(width: pile.x - frame.midX, height: pile.y - frame.midY + 6)
            ZStack {
                ForEach(numbers, id: \.self) { number in
                    let position = number - table.top
                    if session.queue.indices.contains(position) {
                        StackedCard(position: position, arrival: arrival(number, size: size, pile: toPile)) {
                            card(session.queue[position], number: number, position: position)
                                .frame(width: size.width, height: size.height)
                        }
                        .zIndex(Double(-position))
                        .transition(.identity)
                    }
                }
                ForEach(table.leaving) { card in
                    LeavingCard(card: card, size: size, pile: toPile) { table.hasLeft(card) }
                        .transition(.identity)
                }
            }
            .offset(y: -8)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private var numbers: [Int] {
        (0..<min(3, session.queue.count)).map { table.top + $0 }
    }

    private func card(_ card: Card, number: Int, position: Int) -> some View {
        let isTop = position == 0
        let held = isTop && drag.number == number ? drag.translation : .zero
        let leaning: Grade? = held.width > 0 ? .gotIt : held.width < 0 ? .notQuite : nil
        return StudyCard(content: card.content, appearance: card.deck.map(CardAppearance.init) ?? CardAppearance(),
                         isTurned: isTop && session.revealed && !showsQuestion,
                         stamp: isTop ? table.stamp ?? leaning : nil,
                         stampStrength: isTop && table.stamp != nil ? 1 : min(1, abs(held.width) / Self.throwDistance),
                         onSpeak: isTop ? onSpeak : nil)
            .rotationEffect(.degrees(Self.angle(dragged: held.width)), anchor: .bottom)
            .offset(x: held.width, y: held.height * 0.35)
            .onTapGesture { if isTop { onTap() } }
            .simultaneousGesture(swipe(number: number), isEnabled: isTop && session.revealed && table.stamp == nil)
            .allowsHitTesting(isTop)
            .accessibilityHidden(!isTop)
            .accessibilityHint(session.revealed ? "" : "Shows the answer")
    }

    private func swipe(number: Int) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .updating($drag) { value, state, _ in
                let isAcross = state.isAcross ?? (abs(value.translation.width) > abs(value.translation.height))
                state = Drag(number: number, translation: isAcross ? value.translation : .zero, isAcross: isAcross)
            }
            .onEnded { value in
                let moved = value.translation
                guard abs(moved.width) > abs(moved.height) else { return }
                let thrown = abs(moved.width) > Self.throwDistance || abs(value.predictedEndTranslation.width) > Self.throwDistance * 2.4
                guard thrown else { return }
                onThrow(moved.width > 0 ? .gotIt : .notQuite, CGSize(width: moved.width, height: moved.height * 0.35))
            }
    }

    private func arrival(_ number: Int, size: CGSize, pile: CGSize) -> CardArrival? {
        if let returning = table.returning, returning.number == number {
            return returning.grade == .gotIt
                ? CardArrival(offset: pile, angle: 16, scale: 0.09, animation: Motion.fromPile)
                : CardArrival(offset: CGSize(width: -size.width * 1.1, height: 0), angle: -8, scale: 1, animation: Motion.deal(0))
        }
        guard !table.isDealt else { return nil }
        // The bottom card lands first.
        let order = min(3, session.queue.count) - 1 - (number - table.top)
        return CardArrival(offset: CGSize(width: order.isMultiple(of: 2) ? size.width * 0.5 : -size.width * 0.5, height: size.height * 1.5),
                           angle: order.isMultiple(of: 2) ? 24 : -24, scale: 1, animation: Motion.deal(order))
    }
}
