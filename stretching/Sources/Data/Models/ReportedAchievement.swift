import Foundation
import SwiftData

/// A milestone the stretcher reports themselves, like a left split, with an optional photo.
@Model
final class ReportedAchievement {
    var id = UUID()
    var kindRaw = ""
    var date = Date.now
    @Attribute(.externalStorage) var photoData: Data?

    var kind: AchievementKind? { AchievementKind(rawValue: kindRaw) }

    init(kind: AchievementKind, date: Date, photoData: Data?) {
        kindRaw = kind.rawValue
        self.date = date
        self.photoData = photoData
    }
}
