import CoreLocation
import Foundation
import SwiftData

/// A recorded walk, run or hike. The route is kept as two parallel coordinate lists.
@Model
final class WorkoutRecord {
    var start: Date
    /// Seconds of moving time, pauses excluded.
    var duration: Double
    var steps: Int
    /// Meters.
    var distance: Double
    var calories: Int
    var kindRaw: String
    var latitudes: [Double]
    var longitudes: [Double]

    init(start: Date, duration: Double, steps: Int, distance: Double, calories: Int, kind: WorkoutKind,
         route: [CLLocationCoordinate2D] = []) {
        self.start = start
        self.duration = duration
        self.steps = steps
        self.distance = distance
        self.calories = calories
        self.kindRaw = kind.rawValue
        self.latitudes = route.map(\.latitude)
        self.longitudes = route.map(\.longitude)
    }

    var kind: WorkoutKind { WorkoutKind(rawValue: kindRaw) ?? .walk }

    var route: [CLLocationCoordinate2D] {
        zip(latitudes, longitudes).map { CLLocationCoordinate2D(latitude: $0, longitude: $1) }
    }

    /// Seconds per kilometer, or nil before any distance.
    var paceSecondsPerKm: Double? {
        distance > 50 ? duration / (distance / 1000) : nil
    }
}
