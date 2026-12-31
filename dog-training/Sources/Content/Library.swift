import Foundation

/// Every course, command and article, read once from the JSON files in `Resources/Content`. Edit
/// those files to change the written content; ids are what progress is stored against.
enum Library {
    static let courses: [Course] = load("courses")
    static let commands: [Command] = load("commands")
    static let articles: [Article] = load("articles")

    static func course(_ id: String) -> Course? { courses.first { $0.id == id } }
    static func command(_ id: String) -> Command? { commands.first { $0.id == id } }
    static func article(_ id: String) -> Article? { articles.first { $0.id == id } }

    /// The course a lesson belongs to.
    static func course(containing lessonID: String) -> Course? {
        courses.first { $0.lessons.contains { $0.id == lessonID } }
    }

    static func lesson(_ id: String) -> Lesson? {
        courses.lazy.flatMap(\.lessons).first { $0.id == id }
    }

    /// The content files name the app as `{app}`, so a renamed app shows its own name.
    private static func load<T: Decodable>(_ name: String) -> [T] {
        guard let url = Bundle.main.url(forResource: name, withExtension: "json"),
              let raw = try? String(contentsOf: url, encoding: .utf8)
        else { return [] }
        let appName = AppConfig.name.replacing("\\", with: "\\\\").replacing("\"", with: "\\\"")
        let text = raw.replacing("{app}", with: appName)
        do {
            return try JSONDecoder().decode([T].self, from: Data(text.utf8))
        } catch {
            // One wrong pose or a missing comma empties the whole list: say where while developing.
            assertionFailure("\(name).json: \(error)")
            return []
        }
    }
}
