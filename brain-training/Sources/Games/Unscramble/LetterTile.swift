import Foundation

/// One letter of the jumble. `id` stays with the tile as it moves into the answer and back.
struct LetterTile: Identifiable, Equatable {
    let id: Int
    let letter: Character
}
