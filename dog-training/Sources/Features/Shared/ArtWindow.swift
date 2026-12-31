import SwiftUI

/// Biscuit standing on a curved floor, filling the space it is given. Tiles, rows and pages show him in
/// one of these; `SceneStage` is for the big moments.
struct ArtWindow: View {
    let pose: MascotPose
    let tint: TileTint
    let size: CGFloat
    var moves = false
    /// The floor line, from the top of the window.
    var floor: CGFloat = 0.8

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width, height = proxy.size.height
            ZStack {
                tint.wall
                Ellipse()
                    .fill(tint.floor)
                    .frame(width: width * 1.7, height: height * 1.1)
                    .position(x: width / 2, y: height * (floor - 0.12 + 0.55))
                Ellipse()
                    .fill(.black.opacity(0.13))
                    .frame(width: size * 0.56, height: size * 0.08)
                    .blur(radius: size * 0.025)
                    .position(x: width / 2, y: height * floor)
                Mascot(pose: pose, size: size, moves: moves)
                    .position(x: width / 2, y: height * floor + size * (0.5 - pose.ground))
            }
        }
        .clipped()
        .accessibilityHidden(true)
    }
}
