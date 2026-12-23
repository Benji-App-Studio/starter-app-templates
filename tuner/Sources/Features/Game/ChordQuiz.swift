import Foundation

/// The questions of one level and how they were answered. Each chord comes up at least once when
/// there are enough questions, and never twice in a row.
struct ChordQuiz {
    let chords: [String]
    let questions: [String]
    private(set) var index = 0
    private(set) var correct = 0
    /// The tile tapped for the current question.
    private(set) var choice: String?
    private(set) var timedOut = false

    var current: String { questions[index] }
    var isAnswered: Bool { choice != nil || timedOut }
    var wasRight: Bool { choice == current }
    var isLast: Bool { index + 1 >= questions.count }

    init(chords: [String], count: Int) {
        var generator = SystemRandomNumberGenerator()
        self.init(chords: chords, count: count, using: &generator)
    }

    init(chords: [String], count: Int, using generator: inout some RandomNumberGenerator) {
        self.chords = chords
        var pool = chords.shuffled(using: &generator)
        var questions: [String] = []
        while questions.count < count {
            if pool.isEmpty { pool = chords.shuffled(using: &generator) }
            var next = pool.removeFirst()
            if next == questions.last, let swap = pool.first {
                pool[0] = next
                next = swap
            }
            questions.append(next)
        }
        self.questions = questions
    }

    mutating func choose(_ chord: String) {
        guard !isAnswered else { return }
        choice = chord
        if chord == current { correct += 1 }
    }

    mutating func timeOut() {
        guard !isAnswered else { return }
        timedOut = true
    }

    mutating func next() {
        guard !isLast else { return }
        index += 1
        choice = nil
        timedOut = false
    }
}
