import SwiftUI

/// Distances inside a feed page, measured from the physical screen edges because pages run
/// under the status bar and the home indicator.
enum FeedLayout {
    static let textTop: CGFloat = 130
    static let textBottom: CGFloat = 250
    static let actionsBottom: CGFloat = 112
    static let actionGap: CGFloat = 40
    static let actionIcon: CGFloat = 26
}
