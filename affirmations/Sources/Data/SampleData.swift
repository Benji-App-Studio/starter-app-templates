import Foundation
import SwiftData

/// A lived-in app for screenshots and demos: favorites, own lines, two collections, history, a
/// six-day streak that includes today, and one custom theme. Settings shows the row in debug
/// builds only. Loading twice does not double anything.
enum SampleData {
    private static let favoriteIDs = [
        "self-love-001", "positive-thinking-002", "gratitude-003", "stress-anxiety-004",
        "growth-001", "happiness-005", "body-002", "love-006",
    ]
    private static let ownLines = [
        "I finish what I start, one small piece at a time.",
        "I am allowed to change my mind.",
        "My mornings belong to me.",
    ]
    private static let collections: [(name: String, ids: [String])] = [
        ("Morning", ["positive-thinking-001", "gratitude-001", "growth-002"]),
        ("Before a big day", ["stress-anxiety-001", "self-love-003"]),
    ]

    static func load(into context: ModelContext, settings: FeedSettings, profile: Profile, now: Date = .now) {
        let calendar = Calendar.current
        let name = profile.trimmedName
        func text(_ id: String) -> String? { AffirmationLibrary.line(id: id)?.rendered(name: name) }

        let existingFavorites = Set(((try? context.fetch(FetchDescriptor<Favorite>())) ?? []).map(\.affirmationID))
        for (offset, id) in favoriteIDs.enumerated() where !existingFavorites.contains(id) {
            guard let line = text(id) else { continue }
            context.insert(Favorite(affirmationID: id, text: line, createdAt: now.addingTimeInterval(Double(-offset) * 5_400)))
        }

        let existingOwn = Set(((try? context.fetch(FetchDescriptor<OwnAffirmation>())) ?? []).map(\.text))
        for (offset, line) in ownLines.enumerated() where !existingOwn.contains(line) {
            context.insert(OwnAffirmation(text: line, createdAt: now.addingTimeInterval(Double(-offset) * 86_400)))
        }

        let existingCollections = Set(((try? context.fetch(FetchDescriptor<AffirmationCollection>())) ?? []).map(\.name))
        for sample in collections where !existingCollections.contains(sample.name) {
            let collection = AffirmationCollection(name: sample.name, createdAt: now.addingTimeInterval(-172_800))
            context.insert(collection)
            for id in sample.ids {
                guard let line = text(id) else { continue }
                let item = CollectionItem(affirmationID: id, text: line)
                context.insert(item)
                item.collection = collection
            }
        }

        let history = AffirmationLibrary.lines(in: "positive-thinking").prefix(6) + AffirmationLibrary.lines(in: "gratitude").prefix(6)
        for (offset, line) in history.enumerated() where !line.needsName {
            context.insert(SeenEntry(affirmationID: line.id, text: line.text, seenAt: now.addingTimeInterval(Double(-offset) * 1_800 - 600)))
        }

        let existingDays = (try? context.fetch(FetchDescriptor<PracticeDay>())) ?? []
        for daysAgo in 0..<6 {
            guard let day = calendar.date(byAdding: .day, value: -daysAgo, to: calendar.startOfDay(for: now)) else { continue }
            if let existing = existingDays.first(where: { calendar.isDate($0.day, inSameDayAs: day) }) {
                existing.lines = max(existing.lines, 5 + daysAgo)
            } else {
                context.insert(PracticeDay(day: day, lines: 5 + daysAgo))
            }
        }

        let hasTheme = ((try? context.fetchCount(FetchDescriptor<CustomTheme>())) ?? 0) > 0
        if !hasTheme {
            context.insert(CustomTheme(name: "My theme 1", topHex: 0x2F6F62, bottomHex: 0x12332E, fontRaw: CardFont.didot.rawValue, lightText: true, uppercase: false))
        }
        try? context.save()

        settings.state.welcomeSeen = true
        settings.state.coachSeen = true
        settings.state.feedSetUp = true
        settings.state.streakIntroSeen = true
        settings.state.shareNudgeSeen = true
        settings.state.reviewAsked = true
        if settings.state.streakGoal == 0 { settings.state.streakGoal = 7 }
        if settings.state.mutedWords.isEmpty { settings.state.mutedWords = ["perfect"] }
    }
}
