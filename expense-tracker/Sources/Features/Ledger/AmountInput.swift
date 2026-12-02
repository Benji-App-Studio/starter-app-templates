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

    /// Why a key press was not taken, so the keypad can say so instead of ignoring it.
    enum Rejection: Hashable, Sendable {
        case tooLarge
        case secondSeparator
        case tooManyDecimals

        func message(currency: String) -> String {
            switch self {
            case .tooLarge: "Amounts go up to \(Money.format(AmountInput.maxCents, currency: currency))"
            case .secondSeparator: "The amount already has decimals"
            case .tooManyDecimals: "Two decimal places at most"
            }
        }
    }

    /// The largest amount the keypad takes: every whole digit and both decimals set to 9.
    static var maxCents: Int {
        var whole = 0
        for _ in 0..<maxWholeDigits { whole = whole * 10 + 9 }
        return whole * 100 + 99
    }

    /// The decimal separator of the person's region, "." or ",". The text is always stored with "."
    /// so parsing never depends on the region; only the key face and the display use this.
    static var decimalSeparator: String {
        Locale.current.decimalSeparator ?? "."
    }

    /// Applies a key. Returns why it was refused, or nil when it was taken (or had nothing to do,
    /// like delete on an empty amount).
    @discardableResult
    mutating func apply(_ key: KeypadKey) -> Rejection? {
        switch key {
        case .backspace:
            if !typed.isEmpty { typed.removeLast() }
        case .decimal:
            if typed.contains(".") { return .secondSeparator }
            typed = typed.isEmpty ? "0." : typed + "."
        case .digit(let digit):
            let parts = typed.split(separator: ".", omittingEmptySubsequences: false)
            if parts.count == 2 {
                guard parts[1].count < 2 else { return .tooManyDecimals }
                typed += String(digit)
            } else if typed == "0" {
                typed = String(digit)
            } else if typed.count < Self.maxWholeDigits {
                typed += String(digit)
            } else {
                return .tooLarge
            }
        }
        return nil
    }

    /// Whole cents, parsed from the text so no floating point is involved.
    var cents: Int {
        let parts = typed.split(separator: ".", omittingEmptySubsequences: false)
        let whole = Int(parts.first ?? "") ?? 0
        var fraction = parts.count > 1 ? String(parts[1]) : ""
        while fraction.count < 2 { fraction += "0" }
        return whole * 100 + (Int(fraction.prefix(2)) ?? 0)
    }

    /// What the display shows while typing: the symbol, the whole part grouped and the fraction as typed,
    /// both in the region's format ("$1,234.5" or "€1.234,5").
    func display(currency: String) -> String {
        let parts = typed.split(separator: ".", omittingEmptySubsequences: false)
        let whole = (Int(parts.first ?? "") ?? 0).formatted(.number.grouping(.automatic))
        let amount = parts.count > 1 ? "\(whole)\(Self.decimalSeparator)\(parts[1])" : whole
        return Money.symbol(currency) + amount
    }
}
