import Foundation
import SwiftData

/// Points earned for one action.
@Model
final class PointsEvent {
    var date: Date
    var kindRaw: String
    var points: Int

    init(date: Date = .now, kind: PointsKind) {
        self.date = date
        kindRaw = kind.rawValue
        points = kind.points
    }

    var kind: PointsKind? { PointsKind(rawValue: kindRaw) }
}
