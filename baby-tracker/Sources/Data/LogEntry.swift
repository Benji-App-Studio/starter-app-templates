import Foundation
import SwiftData

/// One logged moment: a feed, a diaper, a nap, a mood check-in. A single table keeps History,
/// Trends and sample data simple; each kind uses the fields it needs and leaves the rest empty.
@Model
final class LogEntry {
    var id: UUID = UUID()
    var kindRaw: String = LogKind.breastfeed.rawValue
    /// A baby's id, or `Profile.parentID` for the parent's own postpartum entries.
    var profileID: UUID = UUID()
    var start: Date = Date.now
    var end: Date?

    // Timers. While a timer runs, `timerSide` and `timerStartedAt` are set; seconds hold what is banked.
    var leftSeconds: Int = 0
    var rightSeconds: Int = 0
    var timerSideRaw: String?
    var timerStartedAt: Date?
    var lastSideRaw: String?

    // Amounts in millilitres.
    var amountML: Double?
    var leftML: Double?
    var rightML: Double?

    /// The main choice: milk kind, diaper kind, meal, routine, mood, or "breastfeed"/"bottle" for combo.
    var subtype: String?
    /// Extra choices: diaper kinds and details, symptoms, vaccines.
    var tags: [String] = []
    var foodsData: Data?
    var medicationsData: Data?
    var flagA: Bool = false
    var flagB: Bool = false
    var intensity: String?

    var weightKg: Double?
    var heightCm: Double?
    var headCm: Double?
    var temperatureC: Double?

    /// Baby first text, milestone id, journal title.
    var title: String = ""
    var notes: String = ""
    @Attribute(.externalStorage) var photo: Data?

    init(kind: LogKind, profileID: UUID, start: Date = .now) {
        self.kindRaw = kind.rawValue
        self.profileID = profileID
        self.start = start
    }

    var kind: LogKind { LogKind(rawValue: kindRaw) ?? .breastfeed }

    var timerSide: Side? {
        get { timerSideRaw.flatMap(Side.init) }
        set { timerSideRaw = newValue?.rawValue }
    }

    var lastSide: Side? {
        get { lastSideRaw.flatMap(Side.init) }
        set { lastSideRaw = newValue?.rawValue }
    }

    var isRunning: Bool { timerStartedAt != nil }

    var foods: [FoodLog] {
        get { foodsData.flatMap { try? JSONDecoder().decode([FoodLog].self, from: $0) } ?? [] }
        set { foodsData = newValue.isEmpty ? nil : try? JSONEncoder().encode(newValue) }
    }

    var medications: [MedicationDose] {
        get { medicationsData.flatMap { try? JSONDecoder().decode([MedicationDose].self, from: $0) } ?? [] }
        set { medicationsData = newValue.isEmpty ? nil : try? JSONEncoder().encode(newValue) }
    }

    /// Seconds on one side including a timer running there now.
    func seconds(_ side: Side, at now: Date = .now) -> Int {
        let banked = side == .right ? rightSeconds : leftSeconds
        return banked + (timerSide == side ? runningSeconds(at: now) : 0)
    }

    /// Seconds the running timer has added since it last started.
    func runningSeconds(at now: Date = .now) -> Int {
        guard let started = timerStartedAt else { return 0 }
        return max(0, Int(now.timeIntervalSince(started)))
    }

    /// A feed measured by time at the breast, not by the amount in a bottle.
    var isAtBreast: Bool { kind == .breastfeed || (kind == .combo && subtype != "bottle") }

    /// The milestone's id. Early sample data kept it in `subtype`.
    var milestoneID: String { title.isEmpty ? subtype ?? "" : title }

    /// When the entry was over: a timer's last second, a sleep's end, or the moment itself.
    func finish(at now: Date = .now) -> Date {
        if kind.isSleep { return isRunning ? now : (end ?? start) }
        return start.addingTimeInterval(duration(at: now))
    }

    /// A sleep belongs to every span it touches; everything else to the one it started in.
    func falls(in span: DateInterval, now: Date = .now) -> Bool {
        if start >= span.start && start < span.end { return true }
        return kind.isSleep && start < span.start && finish(at: now) > span.start
    }

    /// The seconds of a sleep that lie inside the span.
    func sleep(in span: DateInterval, now: Date = .now) -> TimeInterval {
        max(0, min(finish(at: now), span.end).timeIntervalSince(max(start, span.start)))
    }

    /// Total duration: timed sides for feeds and pumps (a single timer banks on the left), start to end for sleep.
    func duration(at now: Date = .now) -> TimeInterval {
        if kind.isSleep {
            return max(0, (isRunning ? now : (end ?? start)).timeIntervalSince(start))
        }
        return TimeInterval(leftSeconds + rightSeconds + runningSeconds(at: now))
    }
}
