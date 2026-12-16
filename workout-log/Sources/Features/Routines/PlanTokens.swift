import SwiftUI

extension Theme.Size {
    /// The 3D icon on a Tracker action card.
    static let trackerArt: CGFloat = 52
    /// How far a My Plan card sits in from the far side, so the cards zig-zag up the path.
    static let planInset: CGFloat = 72
    /// The height of the winding path between two My Plan cards.
    static let planConnector: CGFloat = 64
    /// The path's stroke.
    static let planStroke: CGFloat = 14
    /// Where the path meets a card on the left and on the right, as fractions of the width.
    static let planLeftStop: CGFloat = 0.42
    static let planRightStop: CGFloat = 0.58
}
