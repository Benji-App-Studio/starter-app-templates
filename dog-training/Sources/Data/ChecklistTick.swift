import Foundation
import SwiftData

/// A ticked row on a checklist lesson.
@Model
final class ChecklistTick {
    var lessonID: String
    var item: String

    init(lessonID: String, item: String) {
        self.lessonID = lessonID
        self.item = item
    }
}
