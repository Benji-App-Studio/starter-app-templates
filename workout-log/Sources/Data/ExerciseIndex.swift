import Foundation

/// Looks exercises up by id across the built-in library and the user's own.
struct ExerciseIndex {
    let all: [ExerciseInfo]
    private let byID: [String: ExerciseInfo]

    init(custom: [CustomExercise]) {
        let builtIn = ExerciseLibrary.all.map {
            ExerciseInfo(id: $0.id, name: $0.name, muscle: $0.muscle, isCustom: false)
        }
        let own = custom.map { ExerciseInfo(id: $0.slug, name: $0.name, muscle: $0.muscle, isCustom: true) }
        all = builtIn + own
        byID = Dictionary(all.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    func info(_ id: String) -> ExerciseInfo {
        byID[id] ?? ExerciseInfo(id: id, name: "Removed exercise", muscle: .core, isCustom: true)
    }

    func name(_ id: String) -> String {
        info(id).name
    }

    /// Grouped by muscle in picker order, each group sorted by name.
    func grouped(matching query: String) -> [MuscleSection] {
        let needle = query.trimmingCharacters(in: .whitespaces)
        let visible = needle.isEmpty ? all : all.filter { $0.name.localizedStandardContains(needle) }
        return MuscleGroup.allCases.compactMap { muscle in
            let items = visible.filter { $0.muscle == muscle }.sorted { $0.name < $1.name }
            return items.isEmpty ? nil : MuscleSection(muscle: muscle, exercises: items)
        }
    }

    func hasExactName(_ name: String) -> Bool {
        let needle = name.trimmingCharacters(in: .whitespaces).lowercased()
        return all.contains { $0.name.lowercased() == needle }
    }
}
