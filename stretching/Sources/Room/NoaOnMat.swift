import SwiftUI

/// Noa on her mat, with the front edge of the mat at the bottom of the space.
struct NoaOnMat: View {
    let art: String
    var isPlaying = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let size = PlayerStage.size(in: proxy.size)
            ZStack {
                PoseMotion(art: art, isPlaying: isPlaying)
                    .laidOnFloor(art)
                    .id(art)
                    .transition(reduceMotion ? AnyTransition(.opacity) : AnyTransition(GlideTransition()))
            }
            .frame(width: size, height: size)
            .offset(y: size * (1 - ArtFloor.front(of: art)))
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .bottom)
            .animation(reduceMotion ? Motion.step : Motion.glide, value: art)
        }
        .accessibilityHidden(true)
    }
}
