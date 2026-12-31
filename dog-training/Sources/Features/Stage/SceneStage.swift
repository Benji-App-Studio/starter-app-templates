import SwiftUI

/// Biscuit in a place. When `place` changes he trots there while the scene passes by, and takes the new
/// pose when he arrives; when only the pose changes he hops into it. This is how the app moves from one
/// question, one lesson page or one training step to the next.
struct SceneStage: View {
    let scenes: [SceneArt]
    let place: Double
    let pose: MascotPose
    let size: CGFloat
    var zoom: CGFloat = 1
    /// Where Biscuit stands, from the left of the window.
    var x: CGFloat = 0.5
    var isPlaying = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Where the stage is now; it follows `place` and `pose`.
    @State private var shownPlace: Double?
    @State private var shownPose: MascotPose?
    @State private var isTrotting = false
    @State private var facesLeft = false
    @State private var isUp = false

    private var scene: SceneArt { scenes[min(max(Int(shownPlace ?? place), 0), scenes.count - 1)] }

    var body: some View {
        GeometryReader { proxy in
            let window = CGSize(width: proxy.size.width, height: max(proxy.size.height, 1))
            let height = max(window.height * zoom, window.width / scene.shape)
            let floor = window.height - height * (1 - scene.floor)
            ZStack(alignment: .topLeading) {
                ScenePanorama(scenes: scenes, place: shownPlace ?? place, zoom: zoom)
                    .frame(width: window.width, height: window.height)
                dog
                    .position(x: window.width * x, y: floor)
            }
            .frame(width: window.width, height: proxy.size.height, alignment: .top)
        }
        .clipped()
        .task(id: Target(place: place, pose: pose)) { await go() }
        .accessibilityHidden(true)
    }

    /// Biscuit with his paws on the point he is placed at. The trot stays in the wings, ready to start.
    private var dog: some View {
        let pose = shownPose ?? pose
        return ZStack {
            Ellipse()
                .fill(.black.opacity(0.17))
                .frame(width: size * (isUp ? 0.44 : 0.56), height: size * 0.09)
                .blur(radius: 5)
            figure(pose, isShown: !isTrotting)
                .id(pose)
                .transition(.identity)
            if !reduceMotion {
                figure(.trot, isShown: isTrotting)
                    .scaleEffect(x: facesLeft ? -1 : 1)
            }
        }
        .frame(width: 0, height: 0)
    }

    private func figure(_ pose: MascotPose, isShown: Bool) -> some View {
        Mascot(pose: pose, size: size, moves: true, isPlaying: isPlaying && isShown)
            .offset(y: size * (0.5 - pose.ground) + (isUp ? -size * 0.07 : 0))
            .opacity(isShown ? 1 : 0)
            .animation(nil, value: isShown)
    }

    private func go() async {
        guard let from = shownPlace, let was = shownPose else {
            shownPlace = place
            shownPose = pose
            return
        }
        if reduceMotion {
            withAnimation(Motion.reduced(Motion.travel, reduceMotion: true)) {
                shownPlace = place
                shownPose = pose
            }
            return
        }
        if from != place {
            facesLeft = place < from
            isTrotting = true
            withAnimation(Motion.travel) { shownPlace = place }
            try? await Task.sleep(for: Motion.travelTakes)
            guard !Task.isCancelled else { return }
        } else if was == pose, !isTrotting {
            return
        }
        withAnimation(Motion.hop) { isUp = true }
        try? await Task.sleep(for: Motion.hopTakes)
        shownPose = pose
        isTrotting = false
        withAnimation(Motion.hop) { isUp = false }
    }

    private struct Target: Equatable {
        let place: Double
        let pose: MascotPose
    }
}
