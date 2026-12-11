import Foundation
import SwiftData

/// A hearted class.
@Model
final class FavoriteClass {
    var classID = ""
    var addedAt = Date.now

    init(classID: String) {
        self.classID = classID
    }
}
