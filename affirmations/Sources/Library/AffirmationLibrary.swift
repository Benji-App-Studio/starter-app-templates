import Foundation

/// The bundled affirmations. Nothing is fetched: edit `affirmations.json` to change the library.
enum AffirmationLibrary {
    static let all: [Affirmation] = load()
    static let byCategory: [String: [Affirmation]] = Dictionary(grouping: all, by: \.category)

    static func lines(in categoryID: String) -> [Affirmation] {
        byCategory[categoryID] ?? []
    }

    static func line(id: String) -> Affirmation? {
        all.first { $0.id == id }
    }

    private static func load() -> [Affirmation] {
        guard let url = Bundle.main.url(forResource: "affirmations", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let lines = try? JSONDecoder().decode([Affirmation].self, from: data)
        else { return [] }
        return lines
    }
}
