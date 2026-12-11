import Foundation

/// A photo to open in the editor, with the recipe to start from. `item` is set when re-editing a
/// photo that is already in the roll.
struct EditorRequest: Identifiable {
    let id = UUID()
    let source: SourceImage
    let recipe: EditRecipe
    let item: RollItem?
}
