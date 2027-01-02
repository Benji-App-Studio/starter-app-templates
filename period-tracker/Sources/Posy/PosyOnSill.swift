import SwiftUI

/// Posy beside the pot. To change what it does, it walks out at the edge and comes back.
struct PosyOnSill: View {
    /// Nil when Posy is not there.
    let pose: PosyPose?
    var isPlaying = true
    let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown: PosyPose?
    @State private var isAway: Bool

    init(pose: PosyPose?, isPlaying: Bool = true, size: CGFloat) {
        self.pose = pose
        self.isPlaying = isPlaying
        self.size = size
        _shown = State(initialValue: pose)
        _isAway = State(initialValue: pose == nil)
    }

    var body: some View {
        ZStack {
            if let shown { PosyView(pose: shown, isPlaying: isPlaying) }
        }
        .frame(width: size, height: size)
        .offset(x: isAway ? size * 1.1 : 0)
        .task(id: pose) { await change() }
    }

    private func change() async {
        guard pose != shown else { return withAnimation(Motion.slide) { isAway = pose == nil } }
        if !isAway, !reduceMotion {
            withAnimation(.easeIn(duration: 0.3)) { isAway = true }
            try? await Task.sleep(for: .seconds(0.32))
        }
        guard !Task.isCancelled else { return }
        shown = pose
        withAnimation(reduceMotion ? nil : Motion.arrive) { isAway = pose == nil }
    }
}
