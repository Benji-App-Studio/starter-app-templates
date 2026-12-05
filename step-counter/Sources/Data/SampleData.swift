import CoreLocation
import Foundation
import SwiftData

/// A believable year and a bit of walking, a few workouts with routes, a weight trend and two challenges.
/// Dates are relative to now; today is filled only up to the current hour.
enum SampleData {
    private static let dayCount = 420
    /// Share of a day's steps that falls in each hour.
    private static let hourShape: [Double] = [0, 0, 0, 0, 0, 0.2, 1.2, 3.4, 6.2, 5.0, 4.0, 4.6,
                                              7.0, 6.0, 4.2, 4.0, 5.2, 7.6, 8.4, 6.6, 4.4, 2.6, 1.0, 0.3]
    private static let routeCenter = CLLocationCoordinate2D(latitude: 52.3584, longitude: 4.8686)

    static func load(into context: ModelContext, profile: Profile) {
        DataWipe.all(in: context)
        var random = SeededRandom(seed: 20_261_205)
        let now = Date.now
        let today = DateMath.startOfDay(now)
        let calendar = Calendar.current
        for offset in (0..<dayCount).reversed() {
            let day = DateMath.addDays(-offset, to: today)
            let steps = steps(for: day, offset: offset, calendar: calendar, random: &random)
            var hourly = spread(steps, random: &random)
            if offset == 0 {
                let hour = calendar.component(.hour, from: now)
                let minuteShare = Double(calendar.component(.minute, from: now)) / 60
                hourly = hourly.enumerated().map { index, value in
                    index < hour ? value : (index == hour ? Int(Double(value) * minuteShare) : 0)
                }
            }
            let total = hourly.reduce(0, +)
            let distance = Double(total) * profile.strideMeters * Double.random(in: 0.95...1.05, using: &random)
            let floors = total / 1_400 + Int.random(in: 0...5, using: &random)
            context.insert(DayActivity(day: day, steps: total, distance: distance, floors: total > 0 ? floors : 0,
                                       hourly: hourly, source: .sample))
        }
        insertWorkouts(today: today, profile: profile, random: &random, context: context)
        insertWeights(today: today, profile: profile, random: &random, context: context)
        context.insert(ChallengeRun(challengeID: "week10k", startDay: DateMath.addDays(-3, to: today)))
        context.insert(ChallengeRun(challengeID: "fifty5", startDay: DateMath.addDays(-24, to: today)))
        try? context.save()
    }

    private static func steps(for day: Date, offset: Int, calendar: Calendar, random: inout SeededRandom) -> Int {
        let weekday = calendar.component(.weekday, from: day)
        let base: Double = switch weekday {
        case 7: 10_400
        case 1: 6_800
        default: 8_200
        }
        // Walking picks up over the last four months.
        let trend = offset < 120 ? 1 + Double(120 - offset) / 600 : 0.92
        let value = if Int.random(in: 0..<100, using: &random) < 4 {
            Int.random(in: 1_200...3_000, using: &random)
        } else {
            Int(base * trend * Double.random(in: 0.62...1.42, using: &random))
        }
        // The seeded 10K week started three days ago; keep it alive so Today shows a running challenge.
        return (1...3).contains(offset) ? max(value, 10_400 + offset * 650) : value
    }

    private static func spread(_ steps: Int, random: inout SeededRandom) -> [Int] {
        let weights = hourShape.map { $0 * Double.random(in: 0.5...1.5, using: &random) }
        let sum = weights.reduce(0, +)
        return weights.map { Int(Double(steps) * $0 / sum) }
    }

    private static func insertWorkouts(today: Date, profile: Profile, random: inout SeededRandom, context: ModelContext) {
        let kinds: [WorkoutKind] = [.walk, .walk, .run, .hike, .walk, .indoorWalk]
        var offset = 2
        var index = 0
        while offset < 75 {
            let kind = kinds[index % kinds.count]
            let start = today.addingTimeInterval(Double(-offset) * 86_400 + Double(Int.random(in: 7...19, using: &random)) * 3600)
            let scale = Double.random(in: 0.7...1.35, using: &random)
            let route = kind.tracksRoute ? loop(size: (kind == .hike ? 1.8 : 1.0) * scale, random: &random) : []
            let distance = route.isEmpty ? Double.random(in: 2_000...3_500, using: &random) : length(of: route)
            let pace = Double.random(in: 0.9...1.1, using: &random)
            let baseSpeed: Double = switch kind {
            case .run: 2.8
            case .hike: 1.15
            case .walk, .indoorWalk: 1.4
            }
            let speed = baseSpeed * pace
            let stepsPerMeter = kind == .run ? 0.85 : 1.3
            context.insert(WorkoutRecord(start: start, duration: distance / speed, steps: Int(distance * stepsPerMeter),
                                         distance: distance,
                                         calories: ActivityMath.calories(meters: distance, weightKg: profile.weightKg, kind: kind),
                                         kind: kind, route: route))
            offset += Int.random(in: 3...6, using: &random)
            index += 1
        }
    }

    /// A wobbly loop of about `size` kilometers' radius-scale around a park.
    private static func loop(size: Double, random: inout SeededRandom) -> [CLLocationCoordinate2D] {
        let points = 48
        let phase = Double.random(in: 0...(2 * .pi), using: &random)
        return (0...points).map { step in
            let angle = Double(step) / Double(points) * 2 * .pi
            let wobble = 1 + 0.12 * sin(angle * 3 + phase)
            let lat = routeCenter.latitude + 0.0055 * size * wobble * sin(angle)
            let lon = routeCenter.longitude + 0.0095 * size * wobble * cos(angle)
            return CLLocationCoordinate2D(latitude: lat, longitude: lon)
        }
    }

    private static func length(of route: [CLLocationCoordinate2D]) -> Double {
        zip(route, route.dropFirst()).reduce(0) { total, pair in
            total + CLLocation(latitude: pair.0.latitude, longitude: pair.0.longitude)
                .distance(from: CLLocation(latitude: pair.1.latitude, longitude: pair.1.longitude))
        }
    }

    private static func insertWeights(today: Date, profile: Profile, random: inout SeededRandom, context: ModelContext) {
        let target = profile.weightKg
        let start = target + 3.4
        let entries = 30
        for entry in 0..<entries {
            let offset = (entries - 1 - entry) * 3
            let progress = Double(entry) / Double(entries - 1)
            let value = start - (start - target) * progress + Double.random(in: -0.35...0.35, using: &random)
            let date = DateMath.addDays(-offset, to: today).addingTimeInterval(7.5 * 3600)
            context.insert(WeightEntry(date: date, kilograms: (value * 10).rounded() / 10))
        }
        profile.weightGoalKg = profile.weightGoalKg ?? ((target - 2) * 10).rounded() / 10
    }
}
