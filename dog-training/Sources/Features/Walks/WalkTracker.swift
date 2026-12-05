import CoreLocation
import Observation

/// Tracks a live walk: the route, the distance and the start time. Uses live location updates
/// with a background activity session, so a walk keeps recording with the screen locked (iOS shows
/// the blue location pill). Time is measured from the start date, so it is always right.
@Observable
final class WalkTracker {
    enum State: Equatable {
        case idle, tracking, denied
    }

    private(set) var state: State = .idle
    private(set) var startedAt: Date?
    private(set) var meters: Double = 0
    private(set) var points: [CLLocationCoordinate2D] = []
    private(set) var latest: CLLocationCoordinate2D?

    private var updates: Task<Void, Never>?
    private var background: CLBackgroundActivitySession?
    private var service: CLServiceSession?
    private var last: CLLocation?

    var isTracking: Bool { state == .tracking }

    func start() {
        guard state != .tracking else { return }
        state = .tracking
        startedAt = .now
        meters = 0
        points = []
        last = nil
        service = CLServiceSession(authorization: .whenInUse)
        background = CLBackgroundActivitySession()
        updates = Task { [weak self] in
            do {
                for try await update in CLLocationUpdate.liveUpdates(.fitness) {
                    guard let self, self.state == .tracking else { return }
                    if update.authorizationDenied || update.authorizationDeniedGlobally {
                        self.fail()
                        return
                    }
                    if let location = update.location { self.add(location) }
                }
            } catch {
                self?.fail()
            }
        }
    }

    /// Ends the walk and returns what it recorded.
    func stop() -> (startedAt: Date, seconds: Int, meters: Double, route: [Double])? {
        defer { reset() }
        guard let startedAt, state == .tracking else { return nil }
        let route = points.flatMap { [$0.latitude, $0.longitude] }
        return (startedAt, Int(Date.now.timeIntervalSince(startedAt)), meters, route)
    }

    func dismissDenied() {
        state = .idle
    }

    private func add(_ location: CLLocation) {
        latest = location.coordinate
        guard location.horizontalAccuracy >= 0, location.horizontalAccuracy < 50 else { return }
        if let last {
            let step = location.distance(from: last)
            guard step >= 3 else { return }
            meters += step
        }
        last = location
        points.append(location.coordinate)
    }

    private func fail() {
        reset()
        state = .denied
    }

    private func reset() {
        updates?.cancel()
        updates = nil
        background?.invalidate()
        background = nil
        service?.invalidate()
        service = nil
        startedAt = nil
        state = .idle
    }
}
