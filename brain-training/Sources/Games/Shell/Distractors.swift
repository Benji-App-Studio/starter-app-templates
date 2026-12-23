import Foundation

/// Wrong answers near the right one: unique, never equal to the answer, never negative, shuffled
/// in with it.
enum Distractors {
    static func options(for answer: Int, near offsets: [Int], count: Int = 4) -> [Int] {
        var wrong: [Int] = []
        for offset in offsets.shuffled() where offset != 0 {
            let value = answer + offset
            if value >= 0, value != answer, !wrong.contains(value) { wrong.append(value) }
            if wrong.count == count - 1 { break }
        }
        var step = 1
        while wrong.count < count - 1 {
            let value = answer + step
            if !wrong.contains(value) { wrong.append(value) }
            step += 1
        }
        return (wrong + [answer]).shuffled()
    }
}
