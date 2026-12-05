import SwiftUI

/// The coach on a tinted disc, breathing slowly. The one idle motion on the screens that use it;
/// still with Reduce Motion.
struct BreathingArt: View {
    let name: String
    var size: CGFloat = Theme.Size.stepArt
    var tint: Tint = .peach

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        PhaseAnimator([false, true]) { grown in
            ArtImage(name: name)
                .frame(width: size, height: size)
                .scaleEffect(grown && !reduceMotion ? 1.03 : 1, anchor: .bottom)
        } animation: { _ in
            .easeInOut(duration: Motion.breath)
        }
        .background {
            Circle().fill(tint.color).padding(size * 0.06)
        }
    }
}
