import CoreLocation
import Foundation
import SwiftData

/// A walk: tracked live with the route, or added by hand.
@Model
final class Walk {
    var name: String
    var startedAt: Date
    var seconds: Int
    var meters: Double
    /// Latitude and longitude pairs, flattened. Empty for walks added by hand.
    var route: [Double]

    init(name: String, startedAt: Date, seconds: Int, meters: Double, route: [Double] = []) {
        self.name = name
        self.startedAt = startedAt
        self.seconds = seconds
        self.meters = meters
        self.route = route
    }

    var coordinates: [CLLocationCoordinate2D] {
        stride(from: 0, to: route.count - 1, by: 2).map {
            CLLocationCoordinate2D(latitude: route[$0], longitude: route[$0 + 1])
        }
    }

    var endedAt: Date { startedAt.addingTimeInterval(TimeInterval(seconds)) }
}
