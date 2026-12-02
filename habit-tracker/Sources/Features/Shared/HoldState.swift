import Foundation

/// What a hold-to-complete surface draws from.
struct HoldState {
    /// How much of the ring is drawn, 0…1. Full when done; an undo hold drains it.
    let fill: Double
    /// True while a finger is down on the surface.
    let isPressing: Bool
}
