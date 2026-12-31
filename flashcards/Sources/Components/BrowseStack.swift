import SwiftUI

/// A stack of cards to look through: a tap turns the top card, the next tap slides it under the stack.
struct BrowseStack: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let cards: [CardContent]
    var appearance = CardAppearance()
    /// Reads the side that shows. The flag is true for the answer.
    var onSpeak: ((CardContent, Bool) -> Void)?
    @State private var table = StudyTable()
    @State private var isTurned = false

    var body: some View {
        GeometryReader { proxy in
            let size = CGSize(width: proxy.size.width, height: max(120, proxy.size.height - 20))
            ZStack {
                ForEach((0..<min(3, cards.count)).map { table.top + $0 }, id: \.self) { number in
                    let position = number - table.top
                    let content = cards[number % cards.count]
                    StackedCard(position: position, arrival: nil) {
                        StudyCard(content: content, appearance: appearance, isTurned: position == 0 && isTurned,
                                  onSpeak: position == 0 && onSpeak != nil ? { onSpeak?(content, isTurned) } : nil)
                            .frame(width: size.width, height: size.height)
                            .onTapGesture(perform: tap)
                    }
                    .zIndex(Double(-position))
                    .allowsHitTesting(position == 0)
                    .accessibilityHidden(position != 0)
                    .transition(.identity)
                }
                ForEach(table.leaving) { card in
                    LeavingCard(card: card, size: size, pile: .zero) { table.hasLeft(card) }
                        .transition(.identity)
                }
            }
            .offset(y: -8)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .accessibilityElement(children: .contain)
        .accessibilityHint("Tap to turn the card, then again for the next one")
        .haptic(.impact(weight: .light), trigger: isTurned) { _, new in new }
    }

    private func tap() {
        guard isTurned, cards.count > 1 else { return isTurned.toggle() }
        withAnimation(Motion.reduced(Motion.moveUp, reduceMotion: reduceMotion)) {
            table.send(cards[table.top % cards.count], appearance: appearance, way: .next, isTurned: true)
            isTurned = false
        }
    }
}
