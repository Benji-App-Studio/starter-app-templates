import Foundation
import Observation
import SwiftData

/// The editable copy of one entry while its sheet is open. Nothing touches SwiftData until `commit`,
/// except timers: starting or stopping one commits at once so a running timer survives a relaunch.
@Observable
final class LogDraft {
    let kind: LogKind
    let profileID: UUID
    private(set) var entry: LogEntry?
    /// Kept apart from `entry`, which must not be read once it is deleted.
    private let entryID: UUID?

    var start: Date
    var end: Date?
    var leftSeconds = 0
    var rightSeconds = 0
    var timerSide: Side?
    var timerStartedAt: Date?
    var lastSide: Side?
    var amountML: Double?
    var leftML: Double?
    var rightML: Double?
    var subtype: String?
    var tags: [String] = []
    var foods: [FoodLog] = []
    var medications: [MedicationDose] = []
    var flagA = false
    var flagB = false
    var intensity: String?
    var weightKg: Double?
    var heightCm: Double?
    var headCm: Double?
    var temperatureC: Double?
    var title = ""
    var notes = ""
    var photo: Data?

    /// What the draft looked like when it was opened or last committed; changes are measured against it.
    private var baseline = ""

    var isNew: Bool { entry == nil }
    var isRunning: Bool { timerStartedAt != nil }
    var hasChanges: Bool { signature != baseline }

    init(kind: LogKind, profileID: UUID, start: Date = .now) {
        self.kind = kind
        self.profileID = profileID
        self.start = start
        entryID = nil
        if kind == .combo { subtype = "breastfeed" }
        if kind == .pump { subtype = "lr" }
        baseline = signature
    }

    /// A new entry of another kind that keeps what does not depend on the kind.
    func turned(into kind: LogKind) -> LogDraft {
        let other = LogDraft(kind: kind, profileID: profileID, start: start)
        other.notes = notes
        other.photo = photo
        return other
    }

    init(entry: LogEntry) {
        self.entry = entry
        entryID = entry.id
        kind = entry.kind
        profileID = entry.profileID
        start = entry.start
        end = entry.end
        leftSeconds = entry.leftSeconds
        rightSeconds = entry.rightSeconds
        timerSide = entry.timerSide
        timerStartedAt = entry.timerStartedAt
        lastSide = entry.lastSide
        amountML = entry.amountML
        leftML = entry.leftML
        rightML = entry.rightML
        subtype = entry.subtype
        tags = entry.tags
        foods = entry.foods
        medications = entry.medications
        flagA = entry.flagA
        flagB = entry.flagB
        intensity = entry.intensity
        weightKg = entry.weightKg
        heightCm = entry.heightCm
        headCm = entry.headCm
        temperatureC = entry.temperatureC
        title = entry.kind == .milestone ? entry.milestoneID : entry.title
        notes = entry.notes
        photo = entry.photo
        baseline = signature
    }

    /// Bottle keeps its milk kind in `subtype`; combo uses `subtype` for its mode, so milk goes in tags there.
    var milk: String? {
        get { kind == .combo ? tags.first { MilkKind(rawValue: $0) != nil } : subtype }
        set {
            if kind == .combo {
                tags.removeAll { MilkKind(rawValue: $0) != nil }
                if let newValue { tags.append(newValue) }
            } else {
                subtype = newValue
            }
        }
    }

    var comboMode: String {
        get { subtype ?? "breastfeed" }
        set { subtype = newValue }
    }

    /// Pumping is logged per side ("lr") or as one total ("total").
    var pumpMode: String {
        get { subtype ?? "lr" }
        set { subtype = newValue }
    }

    // MARK: Timers

    func seconds(_ side: Side, at now: Date) -> Int {
        let banked = side == .right ? rightSeconds : leftSeconds
        guard timerSide == side, let started = timerStartedAt else { return banked }
        return banked + max(0, Int(now.timeIntervalSince(started)))
    }

    func totalSeconds(at now: Date) -> Int {
        if kind.isSleep {
            let finish = isRunning ? now : (end ?? start)
            return max(0, Int(finish.timeIntervalSince(start)))
        }
        let running = timerStartedAt.map { max(0, Int(now.timeIntervalSince($0))) } ?? 0
        return leftSeconds + rightSeconds + running
    }

    /// Starts a side (or the single timer). Switching sides banks the side that was running.
    func startTimer(_ side: Side, now: Date = .now) {
        if isRunning { bankRunning(now: now) }
        if kind.isSleep {
            // A sleep that was stopped too early goes on from its own start.
            if end == nil { start = now }
            end = nil
        } else if leftSeconds + rightSeconds == 0 {
            start = now
        }
        timerSide = side
        timerStartedAt = now
        if side != .single { lastSide = side }
    }

    func stopTimer(now: Date = .now) {
        guard isRunning else { return }
        bankRunning(now: now)
        if kind.isSleep { end = now }
        timerSide = nil
        timerStartedAt = nil
    }

    private func bankRunning(now: Date) {
        guard let side = timerSide, let started = timerStartedAt else { return }
        let elapsed = max(0, Int(now.timeIntervalSince(started)))
        if kind.isSleep { return }
        if side == .right { rightSeconds += elapsed } else { leftSeconds += elapsed }
        timerStartedAt = now
    }

    // MARK: Saving

    /// Puts a deleted entry back as it was, under its old id.
    func restore(in context: ModelContext) -> LogEntry {
        let id = entryID
        entry = nil
        let restored = commit(in: context)
        if let id { restored.id = id }
        try? context.save()
        return restored
    }

    /// Writes the draft into its entry, inserting one if needed, and saves.
    @discardableResult
    func commit(in context: ModelContext) -> LogEntry {
        let target = entry ?? {
            let created = LogEntry(kind: kind, profileID: profileID, start: start)
            context.insert(created)
            return created
        }()
        target.start = start
        target.end = kind.isSleep && !isRunning ? (end ?? start) : end
        target.leftSeconds = leftSeconds
        target.rightSeconds = rightSeconds
        target.timerSide = timerSide
        target.timerStartedAt = timerStartedAt
        target.lastSide = lastSide
        target.amountML = amountML
        target.leftML = leftML
        target.rightML = rightML
        target.subtype = subtype
        target.tags = tags
        target.foods = foods
        target.medications = medications
        target.flagA = flagA
        target.flagB = flagB
        target.intensity = intensity
        target.weightKg = weightKg
        target.heightCm = heightCm
        target.headCm = headCm
        target.temperatureC = temperatureC
        target.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        target.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        target.photo = photo
        try? context.save()
        entry = target
        baseline = signature
        return target
    }

    /// Something worth saving: a timer, an amount, a choice, a measurement or a note.
    var isSaveable: Bool {
        switch kind {
        case .breastfeed: leftSeconds + rightSeconds > 0 || isRunning
        case .combo: subtype == "bottle" ? amountML != nil : (leftSeconds + rightSeconds > 0 || isRunning)
        case .bottle, .hydration: amountML != nil
        case .solids: !foods.isEmpty || subtype != nil
        case .pump: leftSeconds + rightSeconds > 0 || isRunning || EntrySummaryDraft.pumpTotal(self) != nil
        case .diaper: !tags.filter { DiaperKind(rawValue: $0) != nil }.isEmpty
        case .sleep, .parentSleep: isRunning || (end ?? start) > start
        case .routine, .parentRoutine, .mood: subtype != nil
        case .first: !title.trimmingCharacters(in: .whitespaces).isEmpty
        case .growth: weightKg != nil || heightCm != nil || headCm != nil
        case .milestone: true
        case .medical, .parentHealth: temperatureC != nil || !medications.isEmpty || !tags.isEmpty || !notes.isEmpty
        case .vaccine: !tags.isEmpty
        case .nutrition: subtype != nil || !foods.isEmpty
        case .journal: !notes.trimmingCharacters(in: .whitespaces).isEmpty || !title.isEmpty
        }
    }

    private var signature: String {
        let parts: [String] = [
            "\(start.timeIntervalSince1970)", "\(end?.timeIntervalSince1970 ?? 0)", "\(leftSeconds)", "\(rightSeconds)",
            timerSide?.rawValue ?? "", "\(timerStartedAt?.timeIntervalSince1970 ?? 0)", lastSide?.rawValue ?? "",
            "\(amountML ?? -1)", "\(leftML ?? -1)", "\(rightML ?? -1)", subtype ?? "", tags.joined(separator: ","),
            foods.map { "\($0.name)\($0.amount ?? "")\($0.reaction ?? "")\($0.texture ?? "")\($0.notes)\($0.allergic)" }.joined(),
            medications.map { "\($0.name)\($0.dose)" }.joined(), "\(flagA)\(flagB)", intensity ?? "",
            "\(weightKg ?? -1)\(heightCm ?? -1)\(headCm ?? -1)\(temperatureC ?? -1000)", title, notes, "\(photo?.count ?? 0)",
        ]
        return parts.joined(separator: "|")
    }
}
