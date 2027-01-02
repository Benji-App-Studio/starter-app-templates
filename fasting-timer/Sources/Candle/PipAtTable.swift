import SwiftUI

/// Pip behind the table. Another pose: he goes down behind the cloth and comes up again.
struct PipAtTable: View {
    let pose: PipPose
    let size: CGFloat
    let isMoving: Bool
    let isResting: Bool
    @State private var shown: PipPose?
    @State private var isDown = false

    var body: some View {
        let current = shown ?? pose
        ZStack {
            ForEach([current]) { item in
                PipClip(pose: item, isMoving: isMoving, isResting: isResting || isDown)
            }
        }
        .frame(width: size, height: size)
        .offset(y: isDown ? size * 0.86 : current == .welcome ? size * 0.16 : 0)
        .task(id: pose) { await change(from: current) }
    }

    private func change(from old: PipPose) async {
        guard shown != nil, pose != old else { shown = pose; return }
        guard isMoving, !pose.follows(old) else { shown = pose; return }
        withAnimation(.easeIn(duration: 0.26)) { isDown = true }
        try? await Task.sleep(for: .milliseconds(280))
        // A new pose can come before this one is up: the last one wins, and he never stays down.
        shown = pose
        withAnimation(.spring(duration: 0.55, bounce: 0.25)) { isDown = false }
    }
}

extension PipPose: Identifiable {
    var id: String { rawValue }
}

/// One pose: the still picture, and the clip over it as soon as it runs.
struct PipClip: View {
    let pose: PipPose
    var isMoving = true
    var isResting = false
    @State private var isReady = false

    var body: some View {
        ZStack {
            Image(decorative: pose.still).resizable().scaledToFit().opacity(isReady ? 0 : 1)
            if isMoving, let clip = pose.clip {
                LoopView(url: clip, loops: pose.loops, isPlaying: !isResting, isReady: $isReady).opacity(isReady ? 1 : 0)
            }
        }
        .onChange(of: isMoving) { if !isMoving { isReady = false } }
        .accessibilityHidden(true)
    }
}
