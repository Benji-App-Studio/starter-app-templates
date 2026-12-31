import SwiftUI

/// Changes the whole screen behind Biscuit's bandana: he runs across and pulls the cloth over the old
/// screen, the new one takes its place, and the end of the cloth follows him out. Taps wait until it is gone.
struct BandanaSwitch<Value: Equatable, Content: View>: View {
    let value: Value
    @ViewBuilder let content: (Value) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown: Value
    /// 0 left of the screen, 1 over all of it, 2 past the right edge.
    @State private var progress = 0.0
    @State private var isMoving = false
    @State private var isWarm = false

    init(value: Value, @ViewBuilder content: @escaping (Value) -> Content) {
        self.value = value
        self.content = content
        _shown = State(initialValue: value)
    }

    var body: some View {
        ZStack {
            if !isWarm, !reduceMotion {
                // The first drawing of the cloth takes the longest. It happens here, behind the first
                // screen, so Biscuit does not stop halfway on his first run.
                BandanaCloth(progress: 0.5)
                    .transition(.identity)
            }
            content(shown)
                .transition(.identity)
            if isMoving {
                Group {
                    if reduceMotion {
                        Theme.cloth.opacity(1 - abs(progress - 1)).ignoresSafeArea()
                    } else {
                        BandanaCloth(progress: progress)
                    }
                }
                .transition(.identity)
            }
        }
        .allowsHitTesting(!isMoving)
        .task {
            try? await Task.sleep(for: Motion.clothWarms)
            isWarm = true
        }
        .task(id: Trigger(value: value)) { await pass() }
    }

    private func pass() async {
        if value != shown {
            if !isMoving || progress > 1 { progress = 0 }
            isMoving = true
            // One frame with the cloth still outside, so its way in has a start.
            try? await Task.sleep(for: Motion.frame)
            await move(to: 1, with: Motion.reduced(Motion.clothComes, reduceMotion: reduceMotion))
            guard !Task.isCancelled else { return }
            shown = value
            try? await Task.sleep(for: Motion.clothHolds)
        }
        // A pass that was replaced on its way leaves the cloth to the next one.
        guard isMoving, !Task.isCancelled else { return }
        await move(to: 2, with: Motion.reduced(Motion.clothGoes, reduceMotion: reduceMotion))
        guard !Task.isCancelled else { return }
        isMoving = false
    }

    /// Returns when the movement has ended on screen, not when it should have.
    private func move(to target: Double, with animation: Animation) async {
        await withCheckedContinuation { continuation in
            withAnimation(animation) {
                progress = target
            } completion: {
                continuation.resume()
            }
        }
    }

    /// Any `Equatable` can start the task.
    private struct Trigger: Equatable {
        let value: Value
    }
}
