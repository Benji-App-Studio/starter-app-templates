import Foundation

extension EditRecipe {
    /// The same look without the print border, for a viewfinder that shows only the picture.
    nonisolated var withoutFrame: EditRecipe {
        var copy = self
        copy.frame = .none
        return copy
    }
}
