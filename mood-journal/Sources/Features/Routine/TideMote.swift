import Foundation

/// A speck of light over the breathing water. All its values come from its number, so the scene draws
/// the same specks every time.
struct TideMote {
    let x: Double
    let radius: Double
    let speed: Double
    let sway: Double
    let seed: Double

    init(_ index: Int) {
        func scatter(_ salt: Double) -> Double {
            let value = sin(Double(index) * 12.9898 + salt * 78.233) * 43758.5453
            return value - value.rounded(.down)
        }
        x = 0.04 + scatter(1) * 0.92
        radius = 2.2 + scatter(2) * 4.6
        speed = 0.045 + scatter(3) * 0.05
        sway = 0.25 + scatter(4) * 0.4
        seed = scatter(5) * 6.28
    }

    /// Where it is on its way up, 0 to 1, over and over.
    func climb(at time: Double) -> Double { (time * speed + seed).truncatingRemainder(dividingBy: 1) }
}
