import CoreLocation
import Foundation
import Observation

/// A workout in progress: the countdown, the clock (pauses excluded), steps from the motion sensor and,
/// outdoors, the GPS route. Everything stays on the phone.
@Observable
final class WorkoutSession {
    let plan: WorkoutPlan
    private(set) var phase = WorkoutPhase.countdown(3)
    private(set) var startDate: Date?
    private(set) var steps = 0
    private(set) var route: [CLLocationCoordinate2D] = []
    private(set) var routeDistance: Double = 0
    private(set) var locationDenied = false

    private let weightKg: Double
    private let strideMeters: Double
    private var accumulated: TimeInterval = 0
    private var resumedAt: Date?
    private var rawSteps = 0
    private var pausedAtRaw = 0
    private var stepOffset = 0
    private var sensorDistance: Double?
    @ObservationIgnored private let motion = MotionReader()
    @ObservationIgnored private var tasks: [Task<Void, Never>] = []
    @ObservationIgnored private var locationSession: CLServiceSession?
    @ObservationIgnored private var lastLocation: CLLocation?

    init(plan: WorkoutPlan, weightKg: Double, strideMeters: Double) {
        self.plan = plan
        self.weightKg = weightKg
        self.strideMeters = strideMeters
    }

    func runCountdown() async {
        // Ask for location as the countdown begins, so the prompt never lands mid-workout.
        if plan.kind.tracksRoute { locationSession = CLServiceSession(authorization: .whenInUse) }
        for value in stride(from: 3, through: 1, by: -1) {
            phase = .countdown(value)
            try? await Task.sleep(for: Motion.countdownTick)
            if Task.isCancelled { return }
        }
        start()
    }

    func elapsed(at date: Date) -> TimeInterval {
        accumulated + (resumedAt.map { date.timeIntervalSince($0) } ?? 0)
    }

    /// Meters: the GPS route outdoors, otherwise the motion sensor or the stride estimate.
    var distance: Double {
        if plan.kind.tracksRoute && routeDistance > 0 { return routeDistance }
        return sensorDistance ?? ActivityMath.distance(steps: steps, strideMeters: strideMeters)
    }

    var calories: Int {
        max(ActivityMath.calories(steps: steps, weightKg: weightKg),
            ActivityMath.calories(meters: distance, weightKg: weightKg, kind: plan.kind))
    }

    func paceSecondsPerKm(at date: Date) -> Double? {
        distance > 50 ? elapsed(at: date) / (distance / 1000) : nil
    }

    /// 0...1 towards the goal, or nil for an open workout.
    func goalProgress(at date: Date, units: UnitSystem) -> Double? {
        guard plan.goal != .open else { return nil }
        let value: Double = switch plan.goal {
        case .open: 0
        case .steps: Double(steps)
        case .calories: Double(calories)
        case .minutes: elapsed(at: date) / 60
        case .distance: Measurement(value: distance, unit: UnitLength.meters).converted(to: units.distanceUnit).value
        }
        return plan.goalValue > 0 ? min(1, value / plan.goalValue) : nil
    }

    func pause() {
        guard phase == .running, let resumedAt else { return }
        accumulated += Date.now.timeIntervalSince(resumedAt)
        self.resumedAt = nil
        pausedAtRaw = rawSteps
        phase = .paused
    }

    func resume() {
        guard phase == .paused else { return }
        stepOffset += rawSteps - pausedAtRaw
        resumedAt = .now
        lastLocation = nil
        phase = .running
    }

    /// Stops the sensors and returns the record to save, or nil when nothing was recorded.
    func finish() -> WorkoutRecord? {
        pause()
        phase = .finished
        stopSensors()
        guard let startDate, accumulated >= 1 else { return nil }
        return WorkoutRecord(start: startDate, duration: accumulated, steps: steps, distance: distance,
                             calories: calories, kind: plan.kind, route: route)
    }

    func cancel() {
        phase = .finished
        stopSensors()
    }

    private func start() {
        let now = Date.now
        startDate = now
        resumedAt = now
        phase = .running
        let stream = motion.updates(from: now)
        tasks.append(Task { [weak self] in
            for await snapshot in stream {
                self?.apply(snapshot)
            }
        })
        if plan.kind.tracksRoute { startLocation() }
    }

    private func apply(_ snapshot: PedometerSnapshot) {
        rawSteps = snapshot.steps
        if phase == .running { steps = max(0, rawSteps - stepOffset) }
        if let meters = snapshot.distance { sensorDistance = meters }
    }

    private func startLocation() {
        if locationSession == nil { locationSession = CLServiceSession(authorization: .whenInUse) }
        tasks.append(Task { [weak self] in
            do {
                for try await update in CLLocationUpdate.liveUpdates(.fitness) {
                    guard let self else { return }
                    if update.authorizationDenied { self.locationDenied = true }
                    if let location = update.location { self.record(location) }
                }
            } catch {
                self?.locationDenied = true
            }
        })
    }

    private func record(_ location: CLLocation) {
        guard phase == .running, location.horizontalAccuracy >= 0, location.horizontalAccuracy < 40 else { return }
        if let lastLocation {
            let step = location.distance(from: lastLocation)
            guard step > 3 else { return }
            routeDistance += step
        }
        lastLocation = location
        route.append(location.coordinate)
    }

    private func stopSensors() {
        tasks.forEach { $0.cancel() }
        tasks.removeAll()
        motion.stopUpdates()
        locationSession?.invalidate()
        locationSession = nil
    }
}
