import Foundation
import SwiftData

/// A lived-in bakery for screenshots: a full wallet, half the furniture placed, a second look owned,
/// and two weeks of sessions. Debug only.
enum SampleData {
    private static let placed = ["window-round", "painting-field", "plant", "shelf", "rug-stripe", "beanbag", "mushroom-lamp", "fairy-lights"]
    private static let owned = placed + ["clock", "cactus", "rug-round"]
    /// Sessions per day, oldest first, and their length.
    private static let perDay = [2, 3, 1, 0, 4, 2, 1, 3, 2, 2, 0, 3, 2, 1]
    private static let lengths = [25, 45, 25, 60, 15]
    private static let tags = ["WORK", "STUDY", "WORK", "READING", "CREATIVE", ""]

    static func load(into context: ModelContext, room: RoomStore, now: Date = .now, calendar: Calendar = .current) {
        var state = room.state
        state.cookies = 420
        state.pies = 12
        state.ownedItems.formUnion(owned)
        state.ownedSkins.insert("blueberry")
        room.state = state
        for id in placed {
            if let item = Catalog.item(id) { room.put(item, in: .bakery) }
        }

        var made = 0
        for (offset, count) in perDay.enumerated() {
            let daysAgo = perDay.count - 1 - offset
            guard let day = calendar.date(byAdding: .day, value: -daysAgo, to: now),
                  let morning = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day) else { continue }
            for index in 0..<count {
                let minutes = lengths[made % lengths.count]
                let tag = tags[made % tags.count]
                made += 1
                let startedAt = morning.addingTimeInterval(TimeInterval(index * 75 * 60))
                let endedAt = startedAt.addingTimeInterval(TimeInterval(minutes * 60))
                guard endedAt < now else { continue }
                let reward = Economy.reward(minutes: minutes, pro: false)
                context.insert(FocusSession(minutes: minutes, startedAt: startedAt, endedAt: endedAt, cookies: reward.cookies, pies: reward.pies, tag: tag))
            }
        }
        try? context.save()
    }
}
