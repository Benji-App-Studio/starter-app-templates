import Foundation

/// The agreements on the region step. Terms and age are required; the reminder is optional.
struct Consents: Equatable {
    var terms = false
    var age = false
    var closeReminder = true

    var requiredMet: Bool { terms && age }
    var all: Bool { terms && age && closeReminder }

    mutating func setAll(_ on: Bool) {
        terms = on
        age = on
        closeReminder = on
    }
}
