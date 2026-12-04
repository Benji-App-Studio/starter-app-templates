import Foundation

/// Maps a weight ruler's ticks to kilograms: half kilos in kg, whole pounds in lb.
struct WeightScale {
    let units: WeightUnit

    private var range: ClosedRange<Double> {
        let kg = OnboardingConfig.weightRangeKg
        return units == .kg ? kg : (kg.lowerBound * WeightUnit.poundsPerKilogram).rounded()...(kg.upperBound * WeightUnit.poundsPerKilogram).rounded()
    }

    private var step: Double { units == .kg ? 0.5 : 1 }

    var count: Int { Int((range.upperBound - range.lowerBound) / step) + 1 }
    /// A long tick every 5 kg or 10 lb.
    var majorEvery: Int { 10 }

    func tick(for kg: Double) -> Int {
        let value = units.fromKilograms(kg)
        let tick = Int(((value - range.lowerBound) / step).rounded())
        return min(max(tick, 0), count - 1)
    }

    func kilograms(for tick: Int) -> Double {
        units.toKilograms(range.lowerBound + Double(tick) * step)
    }

    /// "57.0" in kg, "126" in lb.
    func text(_ kg: Double) -> String {
        let value = units.fromKilograms(kg)
        return units == .kg
            ? value.formatted(.number.precision(.fractionLength(1)))
            : Int(value.rounded()).formatted(.number.grouping(.never))
    }

    var unitLabel: String { units == .kg ? OnboardingConfig.kgLabel : OnboardingConfig.lbsLabel }
}
