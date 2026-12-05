import Foundation
import SwiftData

/// One timed session on a command, with the tries tallied during it.
@Model
final class TrainingSession {
    var commandID: String
    var date: Date
    var seconds: Int
    var successes: Int
    var attempts: Int

    init(commandID: String, date: Date = .now, seconds: Int, successes: Int, attempts: Int) {
        self.commandID = commandID
        self.date = date
        self.seconds = seconds
        self.successes = successes
        self.attempts = attempts
    }
}
