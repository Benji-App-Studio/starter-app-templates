import Foundation
import SwiftData

/// A class planned for a day and time, from the + on a class card. It can carry a reminder.
@Model
final class ScheduledClass {
    var id = UUID()
    var classID = ""
    var date = Date.now
    var remind = false

    init(classID: String, date: Date, remind: Bool) {
        self.classID = classID
        self.date = date
        self.remind = remind
    }
}
