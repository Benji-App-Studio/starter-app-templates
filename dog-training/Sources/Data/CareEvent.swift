import Foundation
import SwiftData

/// A calendar event: a vet visit, grooming, a vaccination, medicine or anything typed in.
@Model
final class CareEvent {
    var title: String
    /// `CareEventKind` raw value.
    var kind: String
    var date: Date
    /// `EventRepeat` raw value.
    var repeats: String
    /// Minutes before the event to notify, nil for no notification.
    var notifyMinutes: Int?
    var note: String
    /// Names this event's reminder. Stored, so it is the same after every app start (a hash of the
    /// record id is not).
    var reminderID: String = UUID().uuidString

    init(title: String, kind: String, date: Date, repeats: String, notifyMinutes: Int?, note: String = "") {
        self.title = title
        self.kind = kind
        self.date = date
        self.repeats = repeats
        self.notifyMinutes = notifyMinutes
        self.note = note
    }

    var notificationID: String { "event-\(reminderID)" }
}
