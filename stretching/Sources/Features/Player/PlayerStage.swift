import SwiftUI

/// Noa on her mat, standing on the floor of the room. A new pose glides in; the second side turns her
/// around.
struct PlayerStage: View {
    let pose: Pose
    let side: Int?
    let isPlaying: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Her size in a space: as wide as the screen, but never higher than the space.
    static func size(in space: CGSize) -> CGFloat { min(space.width, space.height * 1.1) }

    /// Where the wall meets the floor, above the bottom of the space: a little behind the mat.
    static func horizon(in space: CGSize) -> CGFloat { size(in: space) * 0.26 }

    var body: some View {
        GeometryReader { proxy in
            let size = Self.size(in: proxy.size)
            ZStack {
                // With Reduce Motion the second side is another picture that fades in, not a turn.
                PoseMotion(art: pose.art, isPlaying: isPlaying)
                    .laidOnFloor(pose.art)
                    .scaleEffect(x: reduceMotion && side == 2 ? -1 : 1)
                    .rotation3DEffect(.degrees(!reduceMotion && side == 2 ? 180 : 0), axis: (0, 1, 0), perspective: 0.35)
                    .animation(Motion.turn, value: side)
                    .id(reduceMotion ? "\(pose.id)-\(side ?? 0)" : pose.id)
                    .transition(reduceMotion ? AnyTransition(.opacity) : AnyTransition(GlideTransition()))
            }
            .frame(width: size, height: size)
            // The front edge of every mat lies at the bottom of the space.
            .offset(y: size * (1 - ArtFloor.front(of: pose.art)))
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .bottom)
            .animation(reduceMotion ? Motion.step : Motion.glide, value: pose.id)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Noa in \(pose.name)")
    }
}
