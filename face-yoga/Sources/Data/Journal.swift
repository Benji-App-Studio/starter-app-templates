import SwiftData
import UIKit

/// The writes the screens share: diary entries, progress photos, points and wiping everything.
enum Journal {
    /// The entry for a day, made on demand.
    static func entry(for day: Date, in context: ModelContext) -> DiaryEntry {
        let start = Calendar.current.startOfDay(for: day)
        let descriptor = FetchDescriptor<DiaryEntry>(predicate: #Predicate { $0.day == start })
        if let found = try? context.fetch(descriptor).first { return found }
        let entry = DiaryEntry(day: start)
        context.insert(entry)
        return entry
    }

    /// Adds points. Daily kinds count once per day and the reminder once ever.
    /// Returns the points added (0 when already earned).
    @discardableResult
    static func award(_ kind: PointsKind, on date: Date = .now, in context: ModelContext) -> Int {
        let raw = kind.rawValue
        let existing = (try? context.fetch(FetchDescriptor<PointsEvent>(predicate: #Predicate { $0.kindRaw == raw }))) ?? []
        switch kind {
        case .reminder:
            if !existing.isEmpty { return 0 }
        case .diary, .checkIn, .selfie:
            if existing.contains(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) { return 0 }
        case .workout:
            break
        }
        // The moment it happened when it is today; midday for an entry made for an earlier day.
        let calendar = Calendar.current
        let stamp = calendar.isDateInToday(date) ? Date.now : calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date
        context.insert(PointsEvent(date: stamp, kind: kind))
        return kind.points
    }

    /// Stores the picture for that day, replacing an earlier one. Throws when the file cannot be written.
    static func savePhoto(_ image: UIImage, for day: Date, in context: ModelContext) throws {
        let name = try SelfieStore.save(image)
        let entry = entry(for: day, in: context)
        if let old = entry.selfieFile { SelfieStore.delete(old) }
        entry.selfieFile = name
        award(.selfie, on: day, in: context)
    }

    /// Deletes the day's photo and the points it earned.
    static func removePhoto(from entry: DiaryEntry, in context: ModelContext) {
        if let name = entry.selfieFile { SelfieStore.delete(name) }
        entry.selfieFile = nil
        let raw = PointsKind.selfie.rawValue
        let events = (try? context.fetch(FetchDescriptor<PointsEvent>(predicate: #Predicate { $0.kindRaw == raw }))) ?? []
        for event in events where Calendar.current.isDate(event.date, inSameDayAs: entry.day) {
            context.delete(event)
        }
    }

    /// Everything the person created: sessions, diary, points and every stored photo.
    static func deleteAll(in context: ModelContext) {
        try? context.delete(model: WorkoutSession.self)
        try? context.delete(model: DiaryEntry.self)
        try? context.delete(model: PointsEvent.self)
        try? context.save()
        SelfieStore.deleteAll()
    }
}
