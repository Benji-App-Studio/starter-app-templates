import Foundation

/// One short lesson: a few plain paragraphs and one small thing to do today.
struct Lesson: Identifiable, Hashable {
    let id: String
    let topic: LessonTopic
    let title: String
    var isPremium = true
    /// Quiz answers ("triggers") that bring this lesson forward.
    var helpsWith: Set<String> = []
    let text: [String]
    let today: String

    /// The order for one person: what they asked for and what makes them snack first, one topic after the
    /// other, so the list never starts with four lessons of the same kind.
    static func ordered(for answers: QuizAnswers) -> [Lesson] {
        let wanted = answers.selections("learning")
        let triggers = answers.snacks ? answers.selections("triggers") : []
        func score(_ lesson: Lesson) -> Int {
            (wanted.contains(lesson.topic.rawValue) ? 2 : 0) + (lesson.helpsWith.isDisjoint(with: triggers) ? 0 : 3)
        }
        let places = Dictionary(uniqueKeysWithValues: LessonTopic.allCases.flatMap { topic in
            all.filter { $0.topic == topic }.enumerated().map { ($0.element.id, $0.offset) }
        })
        return all.enumerated().sorted { left, right in
            let first = (-score(left.element), places[left.element.id] ?? 0, left.offset)
            let second = (-score(right.element), places[right.element.id] ?? 0, right.offset)
            return first < second
        }.map(\.element)
    }
}
