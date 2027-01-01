import Foundation

/// Formats amounts in the chosen currency. Decimals follow the Settings switch.
enum Money {
    static func format(_ value: Double, code: String, decimals: Bool, signed: Bool = false) -> String {
        let style = FloatingPointFormatStyle<Double>.Currency(code: code)
            .precision(.fractionLength(decimals ? 2 : 0))
            .sign(strategy: signed ? .always(showZero: false) : .automatic)
        return value.formatted(style)
    }

    /// The symbol exactly as `format` prints it in the current locale ("$", not "US$"), so the editor's
    /// amount reads the same as every total in the app.
    static func symbol(_ code: String) -> String {
        let sample = 0.0.formatted(FloatingPointFormatStyle<Double>.Currency(code: code).precision(.fractionLength(0)))
        let symbol = sample.filter { !$0.isNumber && !$0.isWhitespace && $0 != "-" }
        return symbol.isEmpty ? code : symbol
    }

    static func name(_ code: String) -> String {
        Locale.current.localizedString(forCurrencyCode: code) ?? code
    }

    /// ISO codes with a readable name, sorted by name, for the searchable currency list.
    static let currencies: [String] = Locale.commonISOCurrencyCodes
        .filter { Locale.current.localizedString(forCurrencyCode: $0) != nil }
        .sorted { name($0) < name($1) }

    /// Reads a typed amount ("1,250.5", "1250,5") as a number; nil when it is not one.
    static func parse(_ text: String) -> Double? {
        let cleaned = String(text.compactMap { digit($0) ?? ($0 == "." || $0 == "," || String($0) == Locale.current.decimalSeparator ? $0 : nil) })
        guard !cleaned.isEmpty else { return nil }
        let separator = Locale.current.decimalSeparator ?? "."
        let grouping = separator == "," ? "." : ","
        return Double(cleaned.replacingOccurrences(of: grouping, with: "").replacingOccurrences(of: separator, with: "."))
    }

    /// 0...9 for a digit of any script, so a keyboard with other numerals works too.
    private static func digit(_ character: Character) -> Character? {
        guard let value = character.wholeNumberValue, (0...9).contains(value) else { return nil }
        return Character(String(value))
    }

    /// What a field keeps of typed or pasted text: digits and one decimal separator with two places.
    /// A fixed length keeps every sum in the range a `Double` holds to the cent.
    static func cleanInput(_ text: String, decimals: Bool) -> String {
        let separator = Locale.current.decimalSeparator ?? "."
        var whole = ""
        var part: String?
        for character in text {
            if let character = digit(character) {
                if let old = part {
                    if old.count < 2 { part = old + String(character) }
                } else if whole.count < 9 {
                    whole.append(character)
                }
            } else if String(character) == separator, decimals, part == nil {
                part = ""
            }
        }
        guard let part else { return whole }
        return (whole.isEmpty ? "0" : whole) + separator + part
    }

    /// A round number, about a fortieth of `total`: what one tap moves on the fill page.
    static func noteSize(for total: Double) -> Double {
        let wanted = max(total, 200) / 40
        let power = pow(10, floor(log10(wanted)))
        let round = [1, 2, 5, 10].map { $0 * power }.min { abs($0 - wanted) < abs($1 - wanted) } ?? 10
        return max(round, 1)
    }

    /// An amount as an editable string, without grouping or symbol.
    static func editable(_ value: Double?, decimals: Bool) -> String {
        guard let value, value != 0 else { return "" }
        return value.formatted(.number.grouping(.never).precision(.fractionLength(decimals ? 0...2 : 0...0)))
    }
}
