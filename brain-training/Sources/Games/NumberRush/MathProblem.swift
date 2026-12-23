import Foundation

/// One sum on the board with its answer. Levels 1–8 grow from small additions to times tables,
/// division and two-step sums. Every answer is a whole number of zero or more.
struct MathProblem: Equatable {
    let text: String
    let answer: Int
    let options: [Int]

    static func make(level: Int) -> MathProblem {
        let r = { (range: ClosedRange<Int>) in Int.random(in: range) }
        let text: String
        let answer: Int
        switch level {
        case 1:
            let a = r(1...9), b = r(1...9)
            (text, answer) = ("\(a) + \(b)", a + b)
        case 2:
            let a = r(5...20), b = r(1...a)
            (text, answer) = Bool.random() ? ("\(a) + \(b)", a + b) : ("\(a) − \(b)", a - b)
        case 3:
            let a = r(2...9), b = r(2...9)
            (text, answer) = ("\(a) × \(b)", a * b)
        case 4:
            let a = r(20...60), b = r(5...a)
            (text, answer) = Bool.random() ? ("\(a) + \(b)", a + b) : ("\(a) − \(b)", a - b)
        case 5:
            let b = r(2...12), q = r(2...12)
            (text, answer) = Bool.random() ? ("\(b) × \(q)", b * q) : ("\(b * q) ÷ \(b)", q)
        case 6:
            let a = r(2...20), b = r(2...9), c = r(2...9)
            (text, answer) = ("\(a) + \(b) × \(c)", a + b * c)
        case 7:
            let a = r(3...12), b = r(3...12), c = r(1...(a * b))
            (text, answer) = ("\(a) × \(b) − \(c)", a * b - c)
        default:
            let a = r(12...25), b = r(3...9), c = r(10...99)
            (text, answer) = ("\(a) × \(b) + \(c)", a * b + c)
        }
        let spread = max(2, answer / 10)
        let offsets = [-1, 1, -2, 2, 10, -10, spread, -spread, spread + 1]
        return MathProblem(text: text, answer: answer, options: Distractors.options(for: answer, near: offsets))
    }
}
