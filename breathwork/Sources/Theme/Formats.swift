import Foundation

enum Formats {
    /// 185 → "3:05".
    static func clock(_ seconds: Int) -> String {
        let s = max(0, seconds)
        return String(format: "%d:%02d", s / 60, s % 60)
    }

    /// 4.62 → "4.6".
    static func seconds(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(1)))
    }

    /// 4 → "4", 2.5 → "2.5".
    static func beat(_ value: Double) -> String {
        value.rounded() == value ? "\(Int(value))" : seconds(value)
    }

    /// "1 day", "6 days".
    static func count(_ value: Int, _ one: String, _ many: String) -> String {
        "\(value) \(value == 1 ? one : many)"
    }

    static func minutes(_ value: Int) -> String {
        "\(value) min"
    }
}
