import CoreMotion

/// CoreMotion calls back on its own queue. The callbacks are built here, outside the main actor,
/// so they never assume they run on it; results reach the app through a continuation.
nonisolated enum PedometerFeed {
    static func handler(_ continuation: AsyncStream<PedometerSnapshot>.Continuation) -> CMPedometerHandler {
        { data, _ in
            if let data { continuation.yield(PedometerSnapshot(data)) }
        }
    }

    static func query(_ pedometer: CMPedometer, from start: Date, to end: Date) async -> PedometerSnapshot? {
        await withCheckedContinuation { continuation in
            pedometer.queryPedometerData(from: start, to: end) { data, _ in
                continuation.resume(returning: data.map(PedometerSnapshot.init))
            }
        }
    }
}
