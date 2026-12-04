import SwiftUI

extension Motion {
    /// The paywall's close button fades in after this long, like the reference.
    static let closeDelay = Duration.seconds(2)
}

extension Theme.Size {
    /// The bell on the trial reminder page and the "trial has started" tour page.
    static let trialBellSize: CGFloat = 112
    static let trialBellBadge: CGFloat = 40
    /// A timeline's round node and the rail that joins the nodes.
    static let milestoneNode: CGFloat = 40
    static let milestoneRail: CGFloat = 6
    /// The avatar on the paywall's rank card.
    static let paywallRankAvatar: CGFloat = 56
}
