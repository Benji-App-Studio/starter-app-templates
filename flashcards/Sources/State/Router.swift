import Observation
import SwiftUI

/// Tab selection, the Home stack, the study session and the Pro sheet, so any screen can open them.
@Observable
final class Router {
    var tab: AppTab = .home
    var homePath: [HomeRoute] = []
    var libraryPath: [StarterDeck] = []
    var study: StudyLaunch?
    /// The paywall over a page, and the one over an open sheet. Only the topmost page can present.
    var pro: ProRequest?
    var proOverSheet: ProRequest?

    func open(_ deck: Deck) {
        tab = .home
        homePath = [.deck(deck)]
    }

    /// Opens the paywall, says why, and goes on with the wish after a purchase.
    func askForPro(_ reason: ProRequest.Reason, fromSheet: Bool = false, then continuation: @escaping () -> Void = {}) {
        let request = ProRequest(reason: reason, continuation: continuation)
        if fromSheet { proOverSheet = request } else { pro = request }
    }
}
