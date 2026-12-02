import Foundation

/// The amount being typed on the keypad, kept as text ("12.5") so a trailing point or zero survives.
nonisolated struct AmountInput: Hashable, Sendable {
    private(set) var typed: String

    static let maxWholeDigits = 7

    init(cents: Int = 0) {
        if cents <= 0 {
            typed = ""
        } else if cents % 100 == 0 {
            typed = String(cents / 100)
        } else {
            let fraction = cents % 100
            typed = "\(cents / 100).\(fraction < 10 ? "0" : "")\(fraction)"
        }
    }

    var isEmpty: Bool { typed.isEmpty }

    mutating func clear() {
        typed = ""
    }

    mutating func apply(_ key: KeypadKey) {
        switch key {
        case .backspace:
            if !typed.isEmpty { typed.removeLast() }
        case .decimal:
            if typed.contains(".") { return }
            typed = typed.isEmpty ? "0." : typed + "."
        case .digit(let digit):
            let parts = typed.split(separator: ".", omittingEmptySubsequences: false)
            if parts.count == 2 {
                if parts[1].count < 2 { typed += String(digit) }
            } else if typed == "0" {
                typed = String(digit)
            } else if typed.count < Self.maxWholeDigits {
                typed += String(digit)
            }
        }
    }

    /// Whole cents, parsed from the text so no floating point is involved.
    var cents: Int {
        let parts = typed.split(separator: ".", omittingEmptySubsequences: false)
        let whole = Int(parts.first ?? "") ?? 0
        var fraction = parts.count > 1 ? String(parts[1]) : ""
        while fraction.count < 2 { fraction += "0" }
        return whole * 100 + (Int(fraction.prefix(2)) ?? 0)
    }

    /// What the display shows while typing: the symbol, the grouped whole part and the fraction as typed.
    func display(currency: String) -> String {
        let parts = typed.split(separator: ".", omittingEmptySubsequences: false)
        let whole = (Int(parts.first ?? "") ?? 0).formatted(.number.grouping(.automatic))
        let amount = parts.count > 1 ? "\(whole).\(parts[1])" : whole
        return Money.symbol(currency) + amount
    }
}
