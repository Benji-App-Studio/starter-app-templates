import Foundation

/// The cups on the shelf, per unit. Ounce cups are stored as their exact millilitre equivalent.
enum CupConfig {
    static func presets(for unit: VolumeUnit) -> [CupPreset] {
        switch unit {
        case .ml:
            [
                CupPreset(id: "small", label: "Small glass", amountMl: 150),
                CupPreset(id: "glass", label: "Glass", amountMl: 250),
                CupPreset(id: "mug", label: "Mug", amountMl: 350),
                CupPreset(id: "bottle", label: "Bottle", amountMl: 500),
                CupPreset(id: "large", label: "Big bottle", amountMl: 750),
            ]
        case .oz:
            [
                CupPreset(id: "small", label: "Small glass", amountMl: Volume.fromOz(6)),
                CupPreset(id: "glass", label: "Glass", amountMl: Volume.fromOz(8)),
                CupPreset(id: "mug", label: "Mug", amountMl: Volume.fromOz(12)),
                CupPreset(id: "bottle", label: "Bottle", amountMl: Volume.fromOz(16)),
                CupPreset(id: "large", label: "Big bottle", amountMl: Volume.fromOz(24)),
            ]
        }
    }

    /// The most one custom drink can be; more is logged as two drinks.
    static let maxPourMl = 2000

    /// The smallest and largest cup, which set how tall a cup glyph is drawn.
    static let smallestMl = 150
    static let largestMl = 750
}
