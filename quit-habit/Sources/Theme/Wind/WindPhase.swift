import SwiftUI

/// Where a part of a page is in the page's turn, over all the levels a page can stand in.
struct WindPhase: DynamicProperty {
    @Environment(\.stepPhase) private var step
    @Environment(\.stepForward) private var stepForward
    @Environment(\.flowPhase) private var flow
    @Environment(\.flowForward) private var flowForward
    @Environment(\.heldPhase) private var held

    /// -1 about to come in, 0 in place, 1 blown away.
    var value: Double { [flow, held, step].first { $0 != 0 } ?? 0 }

    /// The same as a side: -1 out on the left, 1 out on the right.
    var side: Double {
        let isForward = step != 0 && flow == 0 && held == 0 ? stepForward : flowForward
        return isForward ? -value : value
    }
}
