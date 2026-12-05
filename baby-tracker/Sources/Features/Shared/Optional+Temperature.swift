import Foundation

extension Optional where Wrapped == Double {
    /// Reads and writes a Celsius value in Fahrenheit when `fahrenheit` is true.
    subscript(converting fahrenheit: Bool) -> Double? {
        get { fahrenheit ? map { $0 * 9 / 5 + 32 } : self }
        set { self = fahrenheit ? newValue.map { ($0 - 32) * 5 / 9 } : newValue }
    }
}
