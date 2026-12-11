import Foundation

/// A row of numbers built from one rule, the number that comes next, and four options. Four terms
/// are shown so the rule is pinned down, and the plain "same step again" guess is never offered as
/// a wrong answer unless it is the right one.
struct NumberSequence: Equatable {
    let terms: [Int]
    let answer: Int
    let options: [Int]

    static func make(level: Int) -> NumberSequence {
        let r = { (range: ClosedRange<Int>) in Int.random(in: range) }
        var terms: [Int]
        switch level {
        case 1:
            let start = r(1...10), step = r(2...5)
            terms = (0..<5).map { start + $0 * step }
        case 2:
            let step = r(3...9), start = r(5 * step...(5 * step + 20))
            terms = (0..<5).map { start - $0 * step }
        case 3:
            let start = r(1...4), ratio = r(2...3)
            terms = (0..<5).map { start * Int(pow(Double(ratio), Double($0))) }
        case 4:
            let start = r(1...10), a = r(1...4), b = r(5...9)
            terms = [start]
            for index in 1..<5 { terms.append(terms[index - 1] + (index.isMultiple(of: 2) ? b : a)) }
        case 5:
            let offset = r(1...5)
            terms = (0..<5).map { ($0 + offset) * ($0 + offset) }
        case 6:
            let start = r(1...10), first = r(1...3)
            terms = [start]
            for index in 1..<5 { terms.append(terms[index - 1] + first + index - 1) }
        case 7:
            var a = r(1...4), b = r(2...6)
            terms = [a, b]
            while terms.count < 5 { (a, b) = (b, a + b); terms.append(b) }
        default:
            let x = r(1...9), y = r(20...30), dx = r(2...4), dy = r(2...4)
            terms = (0..<5).map { $0.isMultiple(of: 2) ? x + ($0 / 2) * dx : y - ($0 / 2) * dy }
        }
        let answer = terms[4]
        let shown = Array(terms.prefix(4))
        let lastStep = shown[3] - shown[2]
        let naive = shown[3] + lastStep
        let offsets = [-1, 1, -2, 2, lastStep + 1, -lastStep, 3, -3, 5]
        var options = Distractors.options(for: answer, near: offsets)
        if naive != answer, let index = options.firstIndex(of: naive) {
            let replacement = (answer + 4...answer + 12).first { !options.contains($0) && $0 != naive } ?? answer + 13
            options[index] = replacement
        }
        return NumberSequence(terms: shown, answer: answer, options: options)
    }
}
