import Foundation
import Observation
import SwiftData

/// The record being written or edited. Nothing touches SwiftData until it is saved, so closing
/// without saving leaves the diary as it was.
@Observable
final class LogDraft {
    private(set) var attackID: UUID?
    var start: Date
    var end: Date?
    var pain: Int?
    var zones: Set<PainZone>
    var symptoms: [ItemRef]
    var triggers: [ItemRef]
    var medications: [MedTaken]
    var reliefs: [ReliefTried]
    var answeredNone: Set<ItemKind>
    var notes: String

    var isNew: Bool { attackID == nil }
    var isOngoing: Bool { end == nil }

    init(attack: Attack?) {
        attackID = attack?.id
        start = attack?.start ?? .now
        end = attack == nil ? nil : attack?.end
        pain = attack?.pain
        zones = Set(attack?.zones ?? [])
        symptoms = attack?.symptoms ?? []
        triggers = attack?.triggers ?? []
        medications = attack?.medications ?? []
        reliefs = attack?.reliefs ?? []
        answeredNone = Set((attack?.answeredNone ?? []).compactMap(ItemKind.init(rawValue:)))
        notes = attack?.notes ?? ""
    }

    /// True once anything has been entered, so closing a fresh draft can skip the question.
    var hasContent: Bool {
        pain != nil || !zones.isEmpty || !symptoms.isEmpty || !triggers.isEmpty || !medications.isEmpty
            || !reliefs.isEmpty || !answeredNone.isEmpty || !notes.isEmpty || end != nil
    }

    var endIsValid: Bool {
        guard let end else { return true }
        return end >= start && start <= .now.addingTimeInterval(60)
    }

    // MARK: Lists

    func selectedUIDs(_ kind: ItemKind) -> Set<String> {
        switch kind {
        case .symptom: Set(symptoms.map(\.uid))
        case .trigger: Set(triggers.map(\.uid))
        case .medication: Set(medications.map(\.item.uid))
        case .relief: Set(reliefs.map(\.item.uid))
        }
    }

    func count(_ kind: ItemKind) -> Int {
        selectedUIDs(kind).count
    }

    /// Adds or removes a symptom, trigger or relief. Medication goes through `setDose`.
    func toggle(_ item: ItemRef, kind: ItemKind) {
        answeredNone.remove(kind)
        switch kind {
        case .symptom: symptoms.toggle(item)
        case .trigger: triggers.toggle(item)
        case .relief:
            if let index = reliefs.firstIndex(where: { $0.item.uid == item.uid }) {
                reliefs.remove(at: index)
            } else {
                reliefs.append(ReliefTried(item: item))
            }
        case .medication:
            if medications.contains(where: { $0.item.uid == item.uid }) {
                removeMedication(item.uid)
            } else {
                setDose(item, amount: 1, takenAt: .now)
            }
        }
    }

    /// Picks the "None" tile for a list, clearing anything else on it; picking it again clears it.
    func toggleNone(_ kind: ItemKind) {
        if answeredNone.contains(kind) {
            answeredNone.remove(kind)
            return
        }
        answeredNone.insert(kind)
        switch kind {
        case .symptom: symptoms = []
        case .trigger: triggers = []
        case .medication: medications = []
        case .relief: reliefs = []
        }
    }

    func medication(_ uid: String) -> MedTaken? {
        medications.first { $0.item.uid == uid }
    }

    func setDose(_ item: ItemRef, amount: Double, takenAt: Date) {
        answeredNone.remove(.medication)
        if let index = medications.firstIndex(where: { $0.item.uid == item.uid }) {
            medications[index].amount = amount
            medications[index].takenAt = takenAt
        } else {
            medications.append(MedTaken(item: item, amount: amount, takenAt: takenAt))
        }
    }

    func removeMedication(_ uid: String) {
        medications.removeAll { $0.item.uid == uid }
    }

    func rate(medication uid: String, _ rating: ReliefRating) {
        guard let index = medications.firstIndex(where: { $0.item.uid == uid }) else { return }
        medications[index].rating = medications[index].rating == rating ? .notRated : rating
    }

    func rate(relief uid: String, _ rating: ReliefRating) {
        guard let index = reliefs.firstIndex(where: { $0.item.uid == uid }) else { return }
        reliefs[index].rating = reliefs[index].rating == rating ? .notRated : rating
    }

    func toggle(_ zone: PainZone) {
        if zones.contains(zone) { zones.remove(zone) } else { zones.insert(zone) }
    }

    /// Copies what was picked last time, for people whose attacks look alike.
    func copyDetails(from attack: Attack) {
        symptoms = attack.symptoms
        triggers = attack.triggers
        zones = Set(attack.zones)
        answeredNone = Set(attack.answeredNone.compactMap(ItemKind.init(rawValue:)))
        medications = attack.medications.map { MedTaken(item: $0.item, amount: $0.amount, takenAt: .now) }
        reliefs = attack.reliefs.map { ReliefTried(item: $0.item) }
    }

    // MARK: Saving

    /// Writes the draft to SwiftData and returns the saved record. `resumeStep` marks a record saved
    /// part way through.
    @discardableResult
    func save(in context: ModelContext, resumeStep: LogStep? = nil) -> Attack {
        let attack: Attack
        if let attackID, let existing = Self.fetch(attackID, in: context) {
            attack = existing
        } else {
            attack = Attack(start: start)
            context.insert(attack)
            attackID = attack.id
        }
        attack.start = start
        attack.end = end
        attack.pain = pain
        attack.painZones = PainZone.allCases.filter(zones.contains).map(\.rawValue)
        attack.symptoms = symptoms
        attack.triggers = triggers
        attack.medications = medications
        attack.reliefs = reliefs
        attack.answeredNone = ItemKind.allCases.filter(answeredNone.contains).map(\.rawValue)
        attack.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        attack.resumeStep = resumeStep?.rawValue
        attack.updatedAt = .now
        try? context.save()
        return attack
    }

    static func fetch(_ id: UUID, in context: ModelContext) -> Attack? {
        let descriptor = FetchDescriptor<Attack>(predicate: #Predicate { $0.id == id })
        return try? context.fetch(descriptor).first
    }
}

private extension Array where Element == ItemRef {
    mutating func toggle(_ item: ItemRef) {
        if let index = firstIndex(where: { $0.uid == item.uid }) {
            remove(at: index)
        } else {
            append(item)
        }
    }
}
