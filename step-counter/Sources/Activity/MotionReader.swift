import CoreMotion

/// Steps, distance and floors from the phone's motion coprocessor. It keeps the last seven days.
final class MotionReader {
    private let pedometer = CMPedometer()

    /// False in the simulator and on devices without a motion coprocessor.
    var isAvailable: Bool { CMPedometer.isStepCountingAvailable() }

    var isDenied: Bool {
        let status = CMPedometer.authorizationStatus()
        return status == .denied || status == .restricted
    }

    func query(from start: Date, to end: Date) async -> PedometerSnapshot? {
        guard isAvailable else { return nil }
        return await PedometerFeed.query(pedometer, from: start, to: end)
    }

    /// Asks for Motion & Fitness access by making one small query; the system shows its prompt the first time.
    /// Runs even where counting is unavailable, so the answer is recorded before the app needs it.
    func requestAccess() async {
        let now = Date.now
        _ = await PedometerFeed.query(pedometer, from: now.addingTimeInterval(-60), to: now)
    }

    /// Running totals since `start`, until `stopUpdates()`.
    func updates(from start: Date) -> AsyncStream<PedometerSnapshot> {
        AsyncStream { continuation in
            guard isAvailable else {
                continuation.finish()
                return
            }
            pedometer.startUpdates(from: start, withHandler: PedometerFeed.handler(continuation))
        }
    }

    func stopUpdates() {
        pedometer.stopUpdates()
    }
}
