import SwiftUI

/// Pip in a pose, breathing slowly. Decorative: screens say in words what the picture shows.
struct Mascot: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let pose: MascotPose
    var size: CGFloat = Theme.Size.mascotHero
    @State private var breathing = false

    var body: some View {
        Image(decorative: pose.rawValue)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            // Scoped so the endless breath animates only the scale, never the layout around Pip.
            .animation(Motion.gated(Motion.breathe, reduceMotion: reduceMotion)) { content in
                content.scaleEffect(breathing ? Motion.breatheScale : 1, anchor: .bottom)
            }
            .task { breathing = !reduceMotion }
            .onChange(of: reduceMotion) { _, reduce in breathing = !reduce }
            .accessibilityHidden(true)
    }
}
