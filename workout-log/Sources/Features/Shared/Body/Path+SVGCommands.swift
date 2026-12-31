import SwiftUI

nonisolated extension Path {
    /// Reads absolute SVG path commands: M, L, C, Q and Z, with numbers split by spaces.
    init(svgCommands text: String) {
        self.init()
        var numbers: [CGFloat] = []
        var command: Character = "M"
        for token in Self.tokens(in: text) {
            if let value = Double(token) {
                numbers.append(value)
                continue
            }
            add(command, numbers)
            numbers.removeAll(keepingCapacity: true)
            command = token.first ?? "Z"
        }
        add(command, numbers)
    }

    private static func tokens(in text: String) -> [Substring] {
        var tokens: [Substring] = []
        var start = text.startIndex
        for index in text.indices {
            let character = text[index]
            guard character.isLetter || character == " " else { continue }
            if start < index { tokens.append(text[start..<index]) }
            if character.isLetter { tokens.append(text[index...index]) }
            start = text.index(after: index)
        }
        if start < text.endIndex { tokens.append(text[start...]) }
        return tokens
    }

    private mutating func add(_ command: Character, _ numbers: [CGFloat]) {
        func point(_ at: Int) -> CGPoint { CGPoint(x: numbers[at], y: numbers[at + 1]) }
        switch (command, numbers.count) {
        case ("M", 2): move(to: point(0))
        case ("L", 2): addLine(to: point(0))
        case ("Q", 4): addQuadCurve(to: point(2), control: point(0))
        case ("C", 6): addCurve(to: point(4), control1: point(0), control2: point(2))
        case ("Z", _): closeSubpath()
        default: break
        }
    }
}
