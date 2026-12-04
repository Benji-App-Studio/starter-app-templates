import SwiftUI

/// Kip in one pose. With `breathes`, the idle mascot grows a hair and back on a slow loop; under
/// Reduce Motion it stays still.
struct Mascot: View {
    let pose: MascotPose
    var size: CGFloat = Theme.Size.mascotLarge
    var breathes = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var inhale = false

    var body: some View {
        Image(decorative: pose.rawValue)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .scaleEffect(inhale ? Motion.breatheScale : 1, anchor: .bottom)
            .accessibilityHidden(true)
            .onAppear {
                guard breathes, !reduceMotion else { return }
                withAnimation(Motion.breathe.repeatForever(autoreverses: true)) { inhale = true }
            }
    }
}
