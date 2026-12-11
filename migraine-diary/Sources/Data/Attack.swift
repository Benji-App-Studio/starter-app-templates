import Foundation
import SwiftData

/// One headache or migraine attack, as the person recorded it. Everything is optional except the
/// start: a record can be saved half done and finished later.
@Model
final class Attack {
    @Attribute(.unique) var id: UUID
    var start: Date
    /// Nil while the attack is still going.
    var end: Date?
    /// 0–10, or nil when the pain step was skipped.
    var pain: Int?
    /// `PainZone` raw values.
    var painZones: [String]
    var symptoms: [ItemRef]
    var triggers: [ItemRef]
    var medications: [MedTaken]
    var reliefs: [ReliefTried]
    /// `ItemKind` raw values where the person picked the "None" / "No idea" tile.
    var answeredNone: [String]
    var notes: String
    /// The log step to reopen at when the record was saved part way through, or nil when complete.
    var resumeStep: String?
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), start: Date, end: Date? = nil, pain: Int? = nil, painZones: [String] = [],
         symptoms: [ItemRef] = [], triggers: [ItemRef] = [], medications: [MedTaken] = [],
         reliefs: [ReliefTried] = [], answeredNone: [String] = [], notes: String = "",
         resumeStep: String? = nil, createdAt: Date = .now) {
        self.id = id
        self.start = start
        self.end = end
        self.pain = pain
        self.painZones = painZones
        self.symptoms = symptoms
        self.triggers = triggers
        self.medications = medications
        self.reliefs = reliefs
        self.answeredNone = answeredNone
        self.notes = notes
        self.resumeStep = resumeStep
        self.createdAt = createdAt
        self.updatedAt = createdAt
    }

    var isOngoing: Bool { end == nil }

    /// How long it lasted, or has lasted so far.
    func duration(now: Date = .now) -> TimeInterval {
        max((end ?? now).timeIntervalSince(start), 0)
    }

    var zones: [PainZone] { painZones.compactMap(PainZone.init(rawValue:)) }
}
