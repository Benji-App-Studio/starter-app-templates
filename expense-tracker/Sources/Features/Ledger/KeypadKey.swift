import Foundation

/// One key on the in-app keypad.
nonisolated enum KeypadKey: Hashable, Sendable {
    case digit(Int)
    case decimal
    case backspace
}
