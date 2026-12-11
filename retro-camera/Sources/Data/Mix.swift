import Foundation
import SwiftData

/// A saved recipe with a name, reusable on any photo.
@Model
final class Mix {
    var id: UUID
    var name: String
    var recipeData: Data
    var createdAt: Date

    init(name: String, recipe: EditRecipe) {
        id = UUID()
        self.name = name
        recipeData = recipe.encoded()
        createdAt = .now
    }

    var recipe: EditRecipe { EditRecipe.decode(recipeData) ?? .original }
}
