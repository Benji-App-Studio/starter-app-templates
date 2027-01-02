import SwiftUI

/// Posy in motion. The still picture stands there until the clip is ready, and instead of it with Reduce Motion.
struct PosyView: View {
    let pose: PosyPose
    var isPlaying = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isReady = false

    var body: some View {
        ZStack {
            Image(pose.image).resizable().scaledToFit().opacity(isReady && !reduceMotion ? 0 : 1)
            if !reduceMotion, let clip = pose.clip {
                LoopView(url: clip, isPlaying: isPlaying, isReady: $isReady).opacity(isReady ? 1 : 0)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .id(pose)
        .onChange(of: pose) { isReady = false }
        .accessibilityHidden(true)
    }
}
