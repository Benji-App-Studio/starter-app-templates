import SwiftUI

extension EnvironmentValues {
    // Where a view is in its turn: -1 about to come in, 0 in place, 1 on its way out. Pages and panes have
    // their own values, because a page's value would not reach its parts through a pane that sets the same one.
    /// The turn of a whole page: onboarding, the paywall, the pages after a workout.
    @Entry var pagePhase = 0.0
    /// The turn of a pane under tabs ("Your rank · Bodygraph · Calculator").
    @Entry var panePhase = 0.0
    /// True when the next thing comes from the right; false on the way back.
    @Entry var pageForward = true
    @Entry var paneForward = true
}
