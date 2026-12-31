import Observation
import SwiftUI

/// What the app shell presents on top of the tabs: the editor, the collage maker and the paywall.
/// Any screen asks for them here instead of presenting them itself.
@Observable
final class StudioModel {
    /// The tab asked for. `TabStrip` winds its page on.
    var tab: AppTab = .roll
    var editor: EditorRequest?
    var collage: CollageStart?
    var paywallShown = false
    /// The prints open in the roll's navigation stack.
    var rollPath: [UUID] = []
    /// Prints filed by the editor or the collage maker that have not been seen in the roll yet. Each
    /// one develops there once.
    var newPrints: Set<UUID> = []
    /// A short confirmation shown at the top of the shell ("Saved to your roll").
    var toast: Toast?

    /// A print is open over the roll, without the tab bar.
    var isPrintOpen: Bool { tab == .roll && !rollPath.isEmpty }

    /// True while something covers the tabs, so the camera can rest.
    var isCovered: Bool { editor != nil || collage != nil || paywallShown }

    func edit(_ source: SourceImage, recipe: EditRecipe, item: RollItem? = nil) {
        editor = EditorRequest(source: source, recipe: recipe, item: item)
    }

    func showToast(_ text: String) {
        toast = Toast(text: text)
    }

    /// Opens one print in the roll, from any tab.
    func openPrint(_ id: UUID) {
        rollPath = [id]
        tab = .roll
    }
}

