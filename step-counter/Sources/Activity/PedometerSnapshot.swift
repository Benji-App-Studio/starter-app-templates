import CoreMotion

/// What the motion coprocessor reports for a stretch of time.
nonisolated struct PedometerSnapshot: Sendable {
    let steps: Int
    /// Meters, when the sensor could estimate it.
    let distance: Double?
    let floors: Int

    init(_ data: CMPedometerData) {
        steps = data.numberOfSteps.intValue
        distance = data.distance?.doubleValue
        floors = data.floorsAscended?.intValue ?? 0
    }
}
