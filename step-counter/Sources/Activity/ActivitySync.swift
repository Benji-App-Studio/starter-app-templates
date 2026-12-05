import Foundation
import HealthKit
import Observation
import SwiftData

/// Fills the `DayActivity` cache from Apple Health (when connected) or the motion sensors, and keeps
/// today current while the app is open. Sample days are never overwritten.
@Observable
final class ActivitySync {
    private(set) var isSyncing = false
    let motion = MotionReader()
    let health = HealthReader()
    private var liveTask: Task<Void, Never>?

    func refresh(context: ModelContext, profile: Profile) async {
        guard !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }
        if profile.healthEnabled && HealthReader.isAvailable {
            await readHealth(context: context, profile: profile)
        }
        if motion.isAvailable {
            await readMotion(context: context, profile: profile)
        }
        try? context.save()
    }

    /// Streams today's steps from the motion sensors into today's row.
    func startLive(context: ModelContext, profile: Profile) {
        stopLive()
        guard motion.isAvailable else { return }
        let start = DateMath.startOfDay(.now)
        let stream = motion.updates(from: start)
        liveTask = Task { [weak self] in
            for await snapshot in stream {
                self?.applyLive(snapshot, day: start, context: context, profile: profile)
            }
        }
    }

    func stopLive() {
        liveTask?.cancel()
        liveTask = nil
        motion.stopUpdates()
    }

    private func applyLive(_ snapshot: PedometerSnapshot, day: Date, context: ModelContext, profile: Profile) {
        guard let row = row(for: day, context: context, source: .motion), row.source != ActivitySource.sample.rawValue,
              snapshot.steps > row.steps else { return }
        let hour = Calendar.current.component(.hour, from: .now)
        var hourly = row.hourly
        hourly[hour] += snapshot.steps - row.steps
        row.hourly = hourly
        row.steps = snapshot.steps
        row.distance = snapshot.distance ?? ActivityMath.distance(steps: snapshot.steps, strideMeters: profile.strideMeters)
        row.floors = max(row.floors, snapshot.floors)
        try? context.save()
    }

    private func readMotion(context: ModelContext, profile: Profile) async {
        let today = DateMath.startOfDay(.now)
        for offset in (0..<7).reversed() {
            let day = DateMath.addDays(-offset, to: today)
            let end = min(DateMath.addDays(1, to: day), .now)
            guard let total = await motion.query(from: day, to: end) else { continue }
            var hourly = Array(repeating: 0, count: 24)
            for hour in 0..<24 {
                let from = day.addingTimeInterval(Double(hour) * 3600)
                guard from < end else { break }
                hourly[hour] = await motion.query(from: from, to: min(from.addingTimeInterval(3600), end))?.steps ?? 0
            }
            let distance = total.distance ?? ActivityMath.distance(steps: total.steps, strideMeters: profile.strideMeters)
            upsert(day: day, steps: total.steps, distance: distance, floors: total.floors, hourly: hourly,
                   source: .motion, context: context)
        }
    }

    private func readHealth(context: ModelContext, profile: Profile) async {
        let today = DateMath.startOfDay(.now)
        let start = DateMath.addDays(-60, to: today)
        let steps = await health.hourly(.stepCount, unit: .count(), from: start, to: .now)
        let meters = await health.hourly(.distanceWalkingRunning, unit: .meter(), from: start, to: .now)
        let flights = await health.hourly(.flightsClimbed, unit: .count(), from: start, to: .now)
        for day in DateMath.days(from: start, to: DateMath.addDays(1, to: today)) {
            var hourly = Array(repeating: 0, count: 24)
            var distance = 0.0
            var floors = 0
            for hour in 0..<24 {
                let key = day.addingTimeInterval(Double(hour) * 3600)
                hourly[hour] = Int(steps[key] ?? 0)
                distance += meters[key] ?? 0
                floors += Int(flights[key] ?? 0)
            }
            let total = hourly.reduce(0, +)
            guard total > 0 else { continue }
            upsert(day: day, steps: total, distance: distance > 0 ? distance : ActivityMath.distance(steps: total, strideMeters: profile.strideMeters),
                   floors: floors, hourly: hourly, source: .health, context: context)
        }
    }

    /// Keeps the higher count when two sources disagree, and never touches sample days.
    private func upsert(day: Date, steps: Int, distance: Double, floors: Int, hourly: [Int], source: ActivitySource,
                        context: ModelContext) {
        guard let row = row(for: day, context: context, source: source),
              row.source != ActivitySource.sample.rawValue, steps >= row.steps else { return }
        row.steps = steps
        row.distance = distance
        row.floors = floors
        row.hourly = hourly
        row.source = source.rawValue
    }

    private func row(for day: Date, context: ModelContext, source: ActivitySource) -> DayActivity? {
        let descriptor = FetchDescriptor<DayActivity>(predicate: #Predicate { $0.day == day })
        if let existing = try? context.fetch(descriptor).first { return existing }
        let row = DayActivity(day: day, source: source)
        context.insert(row)
        return row
    }
}
