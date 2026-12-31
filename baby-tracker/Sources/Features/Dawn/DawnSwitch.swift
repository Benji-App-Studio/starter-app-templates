import SwiftUI

/// Changes the whole screen behind a sunrise: the light comes up over the old screen, the new one takes
/// its place, and the light rises off it. Taps wait until it is gone.
struct DawnSwitch<Value: Equatable, Content: View>: View {
    let value: Value
    @ViewBuilder let content: (Value) -> Content
    @State private var shown: Value
    /// 0 below the screen, 1 over all of it, 2 above it.
    @State private var progress = 0.0
    @State private var isMoving = false

    init(value: Value, @ViewBuilder content: @escaping (Value) -> Content) {
        self.value = value
        self.content = content
        _shown = State(initialValue: value)
    }

    var body: some View {
        ZStack {
            content(shown)
            if isMoving {
                Dawn(progress: progress)
                    .transition(.identity)
            }
        }
        .allowsHitTesting(!isMoving)
        .task(id: Trigger(value: value)) { await pass() }
    }

    private func pass() async {
        if value != shown {
            if !isMoving || progress > 1 { progress = 0 }
            isMoving = true
            // One frame with the light still below the screen, so its way up has a start.
            try? await Task.sleep(for: Motion.frame)
            await move(to: 1, with: Motion.dawnComes)
            guard !Task.isCancelled else { return }
            shown = value
            try? await Task.sleep(for: Motion.dawnHolds)
        }
        // A pass that was replaced on its way leaves the light to the next one.
        guard isMoving, !Task.isCancelled else { return }
        await move(to: 2, with: Motion.dawnGoes)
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
