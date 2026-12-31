import Foundation

/// The planned change from the current weight to the target, as the weight-goal pages print it.
struct OnboardingWeightChange {
    let currentKg: Double
    let targetKg: Double

    var deltaKg: Double { targetKg - currentKg }
    /// Under half a kilo either way counts as holding steady.
    var isSteady: Bool { abs(deltaKg) < 0.5 }
    var isLoss: Bool { deltaKg < 0 }
    var share: Double { currentKg > 0 ? abs(deltaKg) / currentKg : 0 }
    var percentText: String { share.formatted(.percent.precision(.fractionLength(1))) }

    /// "7 kg" or "15 lb", without a sign.
    func amount(_ units: WeightUnit) -> String { Formats.weightGap(currentKg, targetKg, units) }

    /// "−7 kg" or "+3 kg".
    func signed(_ units: WeightUnit) -> String { (isLoss ? "−" : "+") + amount(units) }
}
