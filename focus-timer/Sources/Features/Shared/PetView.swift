import SwiftUI

/// The pet in one pose. Where the look has a moving loop for the pose it plays; other poses breathe
/// slowly. `moves: false`, and Reduce Motion, show the still art. Poses melt into each other.
struct PetView: View {
    let skin: Skin
    let pose: Pose
    let size: CGFloat
    var moves = true

    var body: some View {
        ZStack {
            PetFigure(art: pose.art(for: skin), loop: moves ? pose.loop(for: skin) : nil, size: size, moves: moves)
                .id("\(skin.id) \(pose.rawValue)")
                .transition(.opacity)
        }
        .frame(width: size, height: size)
        .animation(Motion.pose, value: pose)
        .accessibilityHidden(true)
    }
}
