import Observation
import SwiftUI

/// What the app shell presents on top of the tabs: the editor, the collage maker and the paywall.
/// Any screen asks for them here instead of presenting them itself.
@Observable
final class StudioModel {
    var tab: AppTab = .roll
    var editor: EditorRequest?
    var collage: CollageLayout?
    var paywallShown = false
    /// A short confirmation shown at the top of the shell ("Saved to your roll").
    var toast: String?

    func edit(_ source: SourceImage, recipe: EditRecipe, item: RollItem? = nil) {
        editor = EditorRequest(source: source, recipe: recipe, item: item)
    }

    func showToast(_ text: String) {
        toast = text
    }
}
