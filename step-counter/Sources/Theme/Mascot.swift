import SwiftUI

/// Pip in a pose, breathing slowly. Decorative: screens say in words what the picture shows.
struct Mascot: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let pose: MascotPose
    var size: CGFloat = Theme.Size.mascotHero
    @State private var breathing = false

    var body: some View {
        Image(pose.rawValue)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .scaleEffect(breathing ? Motion.breatheScale : 1, anchor: .bottom)
            .animation(Motion.gated(Motion.breathe, reduceMotion: reduceMotion), value: breathing)
            .onAppear { breathing = !reduceMotion }
            .onChange(of: reduceMotion) { _, reduce in breathing = !reduce }
            .accessibilityHidden(true)
    }
}
