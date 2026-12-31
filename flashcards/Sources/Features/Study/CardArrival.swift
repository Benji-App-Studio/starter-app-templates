import SwiftUI

/// Where a card of the study stack starts, and how it moves to its place.
struct CardArrival {
    let offset: CGSize
    let angle: Double
    let scale: CGFloat
    let animation: Animation
}
