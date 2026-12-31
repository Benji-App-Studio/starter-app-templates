import CoreLocation
import Observation

/// Tracks a live walk: the route, the distance and the start time. Uses live location updates
/// with a background activity session, so a walk keeps recording with the screen locked (iOS shows
/// the blue location pill). Time is measured from the start date, so it is always right. The
/// walk is written to a file at its second point and every fifth one, in case iOS ends the app.
@Observable
final class WalkTracker {
    enum State: Equatable {
        case idle, tracking, denied
    }

    private(set) var state: State = .idle
    private(set) var startedAt: Date?
    private(set) var meters: Double = 0
    private(set) var points: [CLLocationCoordinate2D] = []

    private var updates: Task<Void, Never>?
    private var background: CLBackgroundActivitySession?
    private var service: CLServiceSession?
    private var last: CLLocation?

    /// False while iOS sends no locations; the time still counts.
    private(set) var hasSignal = true

    var isTracking: Bool { state == .tracking }

    private var route: [Double] { points.flatMap { [$0.latitude, $0.longitude] } }

    func start() {
        guard state != .tracking else { return }
        state = .tracking
        startedAt = .now
        meters = 0
        points = []
        last = nil
        hasSignal = true
        service = CLServiceSession(authorization: .whenInUse)
        background = CLBackgroundActivitySession()
        updates = Task { [weak self] in await self?.follow() }
    }

    /// Takes in locations until the walk ends. When they stop (location turned off, an error) the walk goes
    /// on with what it has, and the distance goes on when they come back.
    private func follow() async {
        while !Task.isCancelled {
            do {
                for try await update in CLLocationUpdate.liveUpdates(.fitness) {
                    guard state == .tracking, !Task.isCancelled else { return }
                    if update.authorizationDenied || update.authorizationDeniedGlobally {
                        guard !points.isEmpty else {
                            reset()
                            state = .denied
                            return
                        }
                        hasSignal = false
                    } else if let location = update.location {
                        hasSignal = true
                        add(location)
                    } else if update.locationUnavailable {
                        hasSignal = false
                    }
                }
            } catch {}
            guard !Task.isCancelled else { return }
            hasSignal = false
            try? await Task.sleep(for: .seconds(5))
        }
    }

    /// Ends the walk and returns what it recorded.
    func stop() -> (startedAt: Date, seconds: Int, meters: Double, route: [Double])? {
        defer { reset() }
        guard let startedAt, state == .tracking else { return nil }
        return (startedAt, Int(Date.now.timeIntervalSince(startedAt)), meters, route)
    }

    func dismissDenied() {
        state = .idle
    }

    private func add(_ location: CLLocation) {
        guard let startedAt, location.timestamp >= startedAt,
              location.horizontalAccuracy >= 0, location.horizontalAccuracy < 50 else { return }
        if let last {
            let step = location.distance(from: last)
            // Standing still moves the fix about; the less exact it is, the further.
            guard step >= max(3, location.horizontalAccuracy / 2) else { return }
            meters += step
        }
        last = location
        points.append(location.coordinate)
        if points.count == 2 || points.count % 5 == 0 {
            WalkDraft(startedAt: startedAt, savedAt: .now, meters: meters, route: route).write()
        }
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
        WalkDraft.remove()
    }
}
