import Foundation

/// A volume drag in progress on a sound disc: where it started and where the finger is now.
struct LevelAdjustment: Equatable {
    let start: Double
    var level: Double

    /// The level in 5% steps, 2...20. Each step is one haptic tick and one commit to the engine.
    var step: Int {
        Int((level * 20).rounded())
    }
}
