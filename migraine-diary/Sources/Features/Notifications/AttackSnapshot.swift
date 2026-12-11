import Foundation

/// The parts of a record the reminders need, copied out so they can cross into async work.
struct AttackSnapshot: Sendable {
    let id: UUID
    let start: Date
    let isOngoing: Bool
    let medications: [MedTaken]

    init(_ attack: Attack) {
        id = attack.id
        start = attack.start
        isOngoing = attack.isOngoing
        medications = attack.medications
    }
}
