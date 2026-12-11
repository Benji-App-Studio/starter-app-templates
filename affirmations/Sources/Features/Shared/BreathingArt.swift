import SwiftUI

/// A painted illustration that breathes slowly while idle. Still with Reduce Motion on.
struct BreathingArt: View {
    let name: String
    let height: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image(name)
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .phaseAnimator([false, true]) { art, inhaled in
                art.scaleEffect(inhaled && !reduceMotion ? 1.025 : 1, anchor: .bottom)
            } animation: { _ in
                .easeInOut(duration: Motion.breath)
            }
            .accessibilityHidden(true)
    }
}
