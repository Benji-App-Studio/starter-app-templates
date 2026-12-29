import SwiftUI

/// A silent, transparent video that repeats without a seam.
struct LoopView: UIViewRepresentable {
    let url: URL
    /// The first frame is on screen.
    let onReady: @MainActor @Sendable () -> Void

    func makeUIView(context: Context) -> LoopPlayerView {
        LoopPlayerView(url: url, onReady: onReady)
    }

    func updateUIView(_ view: LoopPlayerView, context: Context) {}
}
