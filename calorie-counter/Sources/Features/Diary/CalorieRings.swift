import SwiftUI

/// The hero: calories against the target on the outer ring, protein, carbs and fat on three thin
/// rings inside it. When `totals` changes every ring trims to its new value in 0.6 s, smooth, with
/// no overshoot.
struct CalorieRings<Center: View>: View {
    let size: CGFloat
    let totals: Totals
    let target: Int
    let macroTargets: Macros
    @ViewBuilder let center: Center

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var geometry: RingGeometry { RingGeometry(size: size) }
    private var isOver: Bool { totals.calories > target }

    var body: some View {
        ZStack {
            RingArc(
                diameter: geometry.outerDiameter,
                lineWidth: geometry.outerStroke,
                progress: fraction(Double(totals.calories), of: Double(target)),
                color: isOver ? Theme.over : Theme.accent,
                track: Theme.track
            )
            RingArc(
                diameter: geometry.proteinDiameter,
                lineWidth: geometry.innerStroke,
                progress: fraction(totals.protein, of: macroTargets.protein),
                color: Theme.protein,
                track: Theme.protein.opacity(Theme.Opacity.macroTrack)
            )
            RingArc(
                diameter: geometry.carbsDiameter,
                lineWidth: geometry.innerStroke,
                progress: fraction(totals.carbs, of: macroTargets.carbs),
                color: Theme.carbs,
                track: Theme.carbs.opacity(Theme.Opacity.macroTrack)
            )
            RingArc(
                diameter: geometry.fatDiameter,
                lineWidth: geometry.innerStroke,
                progress: fraction(totals.fat, of: macroTargets.fat),
                color: Theme.fat,
                track: Theme.fat.opacity(Theme.Opacity.macroTrack)
            )
            center
                .frame(width: geometry.centerWidth)
                .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
        .frame(width: size, height: size)
        .animation(Motion.ring(reduceMotion: reduceMotion), value: totals)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Calories")
        .accessibilityValue(accessibilityValue)
    }

    private func fraction(_ value: Double, of goal: Double) -> Double {
        goal > 0 ? value / goal : 0
    }

    private var accessibilityValue: String {
        let left = target - totals.calories
        let status = left >= 0 ? "\(left.formatted()) left" : "\(abs(left).formatted()) over"
        return "\(totals.calories.formatted()) of \(target.formatted()) eaten, \(status). "
            + "Protein \(Int(totals.protein.rounded())) of \(Int(macroTargets.protein)) grams, "
            + "carbs \(Int(totals.carbs.rounded())) of \(Int(macroTargets.carbs)) grams, "
            + "fat \(Int(totals.fat.rounded())) of \(Int(macroTargets.fat)) grams."
    }
}
