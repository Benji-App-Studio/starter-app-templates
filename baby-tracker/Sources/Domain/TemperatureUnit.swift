import Foundation

/// How a temperature is shown and typed. Stored values are always °C.
enum TemperatureUnit: String, CaseIterable, Identifiable, Sendable {
    case celsius, fahrenheit

    var id: String { rawValue }
    var title: String { self == .celsius ? "°C" : "°F" }

    func value(fromCelsius celsius: Double) -> Double { self == .celsius ? celsius : celsius * 9 / 5 + 32 }
    func celsius(from value: Double) -> Double { self == .celsius ? value : (value - 32) * 5 / 9 }

    func format(_ celsius: Double) -> String {
        "\(value(fromCelsius: celsius).formatted(.number.precision(.fractionLength(1)))) \(title)"
    }
}
