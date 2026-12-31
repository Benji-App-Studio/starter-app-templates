import SwiftUI

/// Swaps whole screens behind a gym's roller shutter: it comes down over the old screen, the new one
/// takes its place, and the shutter goes up. Taps wait until it is open again. Work that would show on
/// the old screen goes in `onCovered`; when that says no, the shutter opens on the old screen again.
struct ShutterSwitch<Value: Equatable, Content: View>: View {
    let value: Value
    let onCovered: () -> Bool
    @ViewBuilder let content: (Value) -> Content
    @State private var shown: Value
    @State private var progress = 0.0
    @State private var isMoving = false
    @State private var landings = 0

    init(value: Value, onCovered: @escaping () -> Bool = { true }, @ViewBuilder content: @escaping (Value) -> Content) {
        self.value = value
        self.onCovered = onCovered
        self.content = content
        _shown = State(initialValue: value)
    }

    var body: some View {
        ZStack {
            content(shown)
            if isMoving {
                Shutter(progress: progress)
                    .transition(.identity)
            }
        }
        .allowsHitTesting(!isMoving)
        .sensoryFeedback(.impact(weight: .heavy), trigger: landings)
        .task(id: Trigger(value: value)) { await pass() }
    }

    private func pass() async {
        if value != shown {
            if !isMoving || progress > 1 { progress = 0 }
            isMoving = true
            // One frame with the shutter still open, so its way down has a start.
            try? await Task.sleep(for: Motion.frame)
            await move(to: 1, with: Motion.shutterDown)
            guard !Task.isCancelled else { return }
            landings += 1
            // The floor frame is on screen before the slow part: building the new screen.
            try? await Task.sleep(for: Motion.frame)
            if onCovered() { shown = value }
            try? await Task.sleep(for: Motion.shutterHolds)
        }
        // A pass that was replaced on its way leaves the shutter to the next one.
        guard isMoving, !Task.isCancelled else { return }
        await move(to: 2, with: Motion.shutterUp)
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
