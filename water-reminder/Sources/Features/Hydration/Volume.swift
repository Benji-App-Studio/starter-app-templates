import Foundation

/// Converting and formatting amounts. Everything is stored in millilitres and shown in the chosen unit.
enum Volume {
    static let mlPerOz = 29.5735
    /// The standard glass used in copy ("about 9 glasses a day") and the empty state's button.
    static let glassMl = 250

    static func toOz(_ ml: Int) -> Double {
        Double(ml) / mlPerOz
    }

    static func fromOz(_ oz: Double) -> Int {
        Int((oz * mlPerOz).rounded())
    }

    /// The millilitres for an amount in `unit`.
    static func ml(from value: Double, in unit: VolumeUnit) -> Int {
        switch unit {
        case .ml: Int(value.rounded())
        case .oz: fromOz(value)
        }
    }

    /// The amount in `unit`, not rounded.
    static func exact(_ ml: Int, in unit: VolumeUnit) -> Double {
        unit == .ml ? Double(ml) : toOz(ml)
    }

    /// The number shown for an amount in `unit`, without the unit.
    static func value(_ ml: Int, in unit: VolumeUnit) -> Int {
        switch unit {
        case .ml: ml
        case .oz: Int(toOz(ml).rounded())
        }
    }

    /// "1,250 ml" or "42 oz".
    static func amount(_ ml: Int, in unit: VolumeUnit) -> String {
        "\(value(ml, in: unit).formatted()) \(unit.symbol)"
    }

    /// For VoiceOver, with the unit said once and spelled out: "1.2 of 2.4 litres" or
    /// "41 of 81 fluid ounces".
    static func spoken(_ part: Int, of whole: Int, in unit: VolumeUnit) -> String {
        switch unit {
        case .ml:
            let litres = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(0...2))
            return "\((Double(part) / 1000).formatted(litres)) of \((Double(whole) / 1000).formatted(litres)) litres"
        case .oz:
            return "\(value(part, in: .oz).formatted()) of \(value(whole, in: .oz).formatted()) fluid ounces"
        }
    }

    /// Short form for headlines: "2.75 L", "2.5 L", "3 L", "750 ml" or "93 oz".
    static func short(_ ml: Int, in unit: VolumeUnit) -> String {
        switch unit {
        case .oz:
            return amount(ml, in: .oz)
        case .ml:
            guard ml >= 1000 else { return amount(ml, in: .ml) }
            let litres = Double(ml) / 1000
            return "\(litres.formatted(.number.precision(.fractionLength(0...2)))) L"
        }
    }
}
