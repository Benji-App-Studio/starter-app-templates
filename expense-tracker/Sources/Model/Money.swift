import Foundation

/// Formats amounts in the chosen currency. Decimals follow the Settings switch.
enum Money {
    static func format(_ value: Double, code: String, decimals: Bool, signed: Bool = false) -> String {
        let style = FloatingPointFormatStyle<Double>.Currency(code: code)
            .precision(.fractionLength(decimals ? 2 : 0))
            .sign(strategy: signed ? .always(showZero: false) : .automatic)
        return value.formatted(style)
    }

    static func symbol(_ code: String) -> String {
        let locale = Locale(identifier: Locale.identifier(fromComponents: [NSLocale.Key.currencyCode.rawValue: code]))
        return locale.currencySymbol ?? code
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
        let cleaned = text.filter { $0.isNumber || $0 == "." || $0 == "," }
        guard !cleaned.isEmpty else { return nil }
        let separator = Locale.current.decimalSeparator ?? "."
        let normalized: String
        if separator == "," {
            normalized = cleaned.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
        } else {
            normalized = cleaned.replacingOccurrences(of: ",", with: "")
        }
        return Double(normalized)
    }

    /// An amount as an editable string, without grouping or symbol.
    static func editable(_ value: Double?, decimals: Bool) -> String {
        guard let value, value != 0 else { return "" }
        return value.formatted(.number.grouping(.never).precision(.fractionLength(decimals ? 0...2 : 0...0)))
    }
}
