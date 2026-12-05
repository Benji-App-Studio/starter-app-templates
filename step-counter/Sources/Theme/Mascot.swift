import SwiftUI

/// Pip in a pose. Decorative: screens say in words what the picture shows.
struct Mascot: View {
    let pose: MascotPose
    var size: CGFloat = Theme.Size.mascotHero

    var body: some View {
        Image(pose.rawValue)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
