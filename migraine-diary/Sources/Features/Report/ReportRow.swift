import Foundation

/// One line of the record listing in the report.
struct ReportRow: Identifiable {
    let id: UUID
    let date: String
    let length: String
    let pain: Int?
    let medication: String
    let notes: String

    init(_ attack: Attack, includeNotes: Bool) {
        id = attack.id
        date = attack.start.formatted(.dateTime.day().month(.abbreviated).year(.twoDigits).hour().minute())
        length = attack.isOngoing ? "Ongoing" : DurationText.short(attack.duration())
        pain = attack.pain
        medication = attack.medications.isEmpty
            ? (attack.answeredNone.contains(ItemKind.medication.rawValue) ? "None" : "–")
            : attack.medications.map { "\($0.item.name) ×\($0.amountText)" }.joined(separator: ", ")
        notes = includeNotes ? attack.notes : ""
    }
}
