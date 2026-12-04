import Foundation

/// Turns a finger position on the big cup into an amount: whole 10 ml steps, or whole ounces.
enum AmountStepper {
    static func amount(level: Double, capacityMl: Int, unit: VolumeUnit) -> Int {
        let raw = min(1, max(0, level)) * Double(capacityMl)
        switch unit {
        case .ml:
            return max(10, Int((raw / 10).rounded()) * 10)
        case .oz:
            let oz = max(1, (raw / Volume.mlPerOz).rounded())
            return Volume.fromOz(oz)
        }
    }
}
