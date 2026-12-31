import Foundation

/// Everything Lithe ships with: poses, classes built from them, and programs built from classes.
/// It is bundled in the app, so it works offline; edit the `Catalog+…` files to change it.
enum Catalog {
    static func pose(_ id: String) -> Pose? { posesByID[id] }

    static func stretchClass(_ id: String) -> StretchClass? { classesByID[id] }

    static func program(_ id: String) -> StretchProgram? { programs.first { $0.id == id } }

    static func classes(in category: ClassCategory) -> [StretchClass] {
        classes.filter { $0.category == category }
    }

    static var newClasses: [StretchClass] { classes.filter(\.isNew) }

    /// The month-long challenge on Home and Programs.
    static var challenge: StretchProgram? { programs.first(where: \.isChallenge) }

    /// One free class a day, the same for everyone on a given date.
    static func dailyStretch(on date: Date, skipping done: Set<String> = []) -> StretchClass? {
        let all = classes.filter(\.isFree)
        // After the first one, another one. When you did them all, start again.
        let rest = all.filter { !done.contains($0.id) }
        let free = rest.isEmpty ? all : rest
        guard !free.isEmpty else { return nil }
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return free[day % free.count]
    }

    /// Classes and poses whose name, area or muscles mention the query.
    static func search(_ query: String) -> [StretchClass] {
        let words = query.lowercased().split(separator: " ").map(String.init)
        guard !words.isEmpty else { return [] }
        return classes.filter { item in
            let text = ([item.title, item.subtitle, item.category.title, item.focus.title] + item.focus.keywords
                + item.poses.flatMap { [$0.name] + $0.muscles + $0.area.keywords })
                .joined(separator: " ").lowercased()
            return words.allSatisfy { text.contains($0) }
        }
    }

    private static let posesByID = Dictionary(uniqueKeysWithValues: poses.map { ($0.id, $0) })
    private static let classesByID = Dictionary(uniqueKeysWithValues: classes.map { ($0.id, $0) })
}
