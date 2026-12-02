import Foundation

/// What the right side of each trail row says.
enum TrailLabels {
    /// The Milestones tab: the date a marker was reached, the time to the next, a lock for the rest.
    case live
    /// The paywall: the date each marker will be reached if the run starts today.
    case planned
}
