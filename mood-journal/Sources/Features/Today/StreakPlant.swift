import SwiftUI

/// The companion that grows with the streak. On a new stage it grows up out of the pot once,
/// smoothly and without overshoot; with Reduce Motion it fades in instead.
struct StreakPlant: View {
    let stage: GrowthStage
    var size: CGFloat = Theme.Size.plant

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let fades = reduceMotion
        let anchor = UnitPoint(x: 0.5, y: PlantMetrics.soilLine)
        let start = fades ? PlantMetrics.fadeFrom : PlantMetrics.growFrom
        ZStack {
            PlantGrowth(stage: stage)
                .keyframeAnimator(initialValue: 1.0, trigger: stage) { content, value in
                    content
                        .scaleEffect(x: fades ? 1 : 0.5 + value / 2, y: fades ? 1 : value, anchor: anchor)
                        .opacity(fades ? value : 1)
                } keyframes: { _ in
                    LinearKeyframe(start, duration: Motion.growStartSeconds)
                    CubicKeyframe(1.0, duration: Motion.growSeconds)
                }
            PlantPot()
        }
        .frame(width: size, height: size)
        .accessibilityElement()
        .accessibilityLabel("Streak plant, \(stage.name.lowercased())")
    }
}
