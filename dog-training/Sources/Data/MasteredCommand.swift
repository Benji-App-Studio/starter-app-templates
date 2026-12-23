import Foundation
import SwiftData

/// A command the dog knows: picked in onboarding, marked "My dog knows this command", or finished
/// in a training session.
@Model
final class MasteredCommand {
    var commandID: String
    var masteredAt: Date

    init(commandID: String, masteredAt: Date = .now) {
        self.commandID = commandID
        self.masteredAt = masteredAt
    }
}
