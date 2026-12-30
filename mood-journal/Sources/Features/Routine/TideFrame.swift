import SwiftUI

/// Where things are in the breathing scene, worked out from the size of the screen: the highest water
/// leaves room for the words, the lowest for the button.
struct TideFrame {
    let size: CGSize
    /// Pip's picture is a square of this side.
    let pip: CGFloat
    /// The surface that carries Pip.
    let level: CGFloat

    /// The part of Pip's picture that is above the water.
    static let waterline: CGFloat = 0.8

    init(size: CGSize, fullness: Double, resting: Double) {
        self.size = size
        pip = min(max(size.height * 0.24, Theme.Size.tidePip.lowerBound), Theme.Size.tidePip.upperBound)
        let high = Theme.Size.tideWords + pip * Self.waterline
        let low = max(size.height - Theme.Size.tideFloor, high + 60)
        let breath = low + (high - low) * fullness
        let rest = min(max(size.height - Theme.Size.tideControls, high), low)
        level = breath + (rest - breath) * resting
    }

    /// The sun's height at the start and at the end of a session.
    var sunset: CGFloat { size.height * 0.78 }
    var sunrise: CGFloat { max(size.height * 0.36, Theme.Size.tideWords) }
}
