import Observation
import SwiftUI

/// Where the cards are while one session is studied. The session decides what happens to a card; the
/// table remembers how it moves.
@Observable
final class StudyTable {
    /// A printed copy of a card on its way off the stack.
    struct Leaving: Identifiable {
        enum Way: Equatable {
            /// "Got it": to the learned pile.
            case pile
            /// "Not quite": out to the side and back under the stack.
            case under
            /// Seen in a preview: the same way, without a stamp.
            case next
            /// Frozen, moved or deleted: off the table.
            case away
        }

        let id = UUID()
        let content: CardContent
        let appearance: CardAppearance
        let way: Way
        /// It leaves with the side up that was seen last.
        let isTurned: Bool
        /// Where the finger let go.
        let start: CGSize
    }

    /// The number of the top card. The cards under it count up from here, so each card stays itself while
    /// the stack moves up.
    private(set) var top = 0
    private(set) var leaving: [Leaving] = []
    /// The stamp on the top card, before it leaves.
    var stamp: Grade?
    /// The card that undo brings back, and how it had left.
    private(set) var returning: (number: Int, grade: Grade)?
    /// The first cards are dealt; later ones are already in the stack.
    var isDealt = false

    func send(_ card: Card, way: Leaving.Way, isTurned: Bool, from start: CGSize = .zero) {
        send(card.content, appearance: card.deck.map(CardAppearance.init) ?? CardAppearance(), way: way, isTurned: isTurned, from: start)
    }

    func send(_ content: CardContent, appearance: CardAppearance, way: Leaving.Way, isTurned: Bool, from start: CGSize = .zero) {
        leaving.append(Leaving(content: content, appearance: appearance, way: way, isTurned: isTurned, start: start))
        stamp = nil
        returning = nil
        top += 1
    }

    func bringBack(_ grade: Grade) {
        stamp = nil
        top -= 1
        returning = (top, grade)
    }

    func hasLeft(_ card: Leaving) {
        leaving.removeAll { $0.id == card.id }
    }
}
