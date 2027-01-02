import SwiftUI

/// A see-through clip from `Resources/Motion`, looping without a seam or running once.
struct LoopView: UIViewRepresentable {
    let url: URL
    var loops = true
    var isPlaying = true
    @Binding var isReady: Bool

    func makeUIView(context: Context) -> LoopPlayerView {
        LoopPlayerView(url: url, loops: loops) { isReady = true }
    }

    func updateUIView(_ view: LoopPlayerView, context: Context) {
        if view.isPlaying != isPlaying { view.isPlaying = isPlaying }
    }

    static func dismantleUIView(_ view: LoopPlayerView, coordinator: ()) {
        view.stop()
    }
}
