import SwiftUI

/// The whole screen and the parts of it that the phone keeps.
struct Screen: Equatable {
    let size: CGSize
    let safeTop: CGFloat
    let safeBottom: CGFloat

    /// From the bottom edge to the foot of the tab bar.
    var barLift: CGFloat { max(12, safeBottom - 8) }
    /// What the tab bar and one row of buttons take.
    var foot: CGFloat { barLift + Theme.Size.tabBar + Theme.Size.button + 34 }
}
