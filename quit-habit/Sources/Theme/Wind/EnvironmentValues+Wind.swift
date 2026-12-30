import SwiftUI

extension EnvironmentValues {
    // Where a page is in its turn: -1 about to come in, 0 in place, 1 blown away. Each level has its own
    // value, because a transition's value does not reach the parts of a page when something between them
    // sets the same one again. `WindPhase` joins them.
    /// The turn of a step inside a flow, or of an onboarding page.
    @Entry var stepPhase = 0.0
    /// The turn of a whole flow that opens from another one.
    @Entry var flowPhase = 0.0
    /// Set by a page itself: 1 while another flow is on top of it, -1 for parts that come in later.
    @Entry var heldPhase = 0.0
    /// True when the wind carries pages towards the left (Next), false for Back; again for each level.
    @Entry var stepForward = true
    @Entry var flowForward = true
    /// False for a tab or page that is out of sight, so its clock and its sky can rest.
    @Entry var isInFront = true
    /// What the first page of a flow shows at the top left: Close when it stands alone, Back when it
    /// was opened from another page.
    @Entry var flowLeading = FlowHeaderButton.close
}
