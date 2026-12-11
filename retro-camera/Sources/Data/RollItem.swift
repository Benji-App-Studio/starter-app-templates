import Foundation
import SwiftData

/// One developed print in the roll: a photo or a collage. The pixels live in files named by `id`
/// (see `RollFiles`); this row holds what is needed to show and re-edit it.
@Model
final class RollItem {
    var id: UUID
    var createdAt: Date
    var kindRaw: String
    /// The recipe the photo was developed with, so it can be opened in the editor again.
    var recipeData: Data?
    var isFavorite: Bool

    init(id: UUID = UUID(), createdAt: Date = .now, kind: RollKind, recipe: EditRecipe?) {
        self.id = id
        self.createdAt = createdAt
        self.kindRaw = kind.rawValue
        self.recipeData = recipe?.encoded()
        self.isFavorite = false
    }

    var kind: RollKind { RollKind(rawValue: kindRaw) ?? .photo }
    var recipe: EditRecipe? { EditRecipe.decode(recipeData) }
}
