import Observation
import SwiftUI

/// Tab selection, the Home stack and the Pro sheet, so any screen can open a deck or the paywall.
@Observable
final class Router {
    var tab: AppTab = .home
    var homePath: [HomeRoute] = []
    var showsPaywall = false

    func open(_ deck: Deck) {
        tab = .home
        homePath = [.deck(deck)]
    }
}
