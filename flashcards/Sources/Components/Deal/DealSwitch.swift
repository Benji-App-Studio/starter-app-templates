import SwiftUI

/// Swaps whole screens behind dealt cards: cards land until they cover the old screen, the new one takes
/// its place, and the cards are swept off. Taps wait until the table is clear. Under Reduce Motion a
/// plain sheet of the card's color fades in and out instead.
struct DealSwitch<Value: Equatable, Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let value: Value
    @ViewBuilder let content: (Value) -> Content
    @State private var shown: Value
    @State private var progress = 0.0
    @State private var isMoving = false
    @State private var landings = 0

    init(value: Value, @ViewBuilder content: @escaping (Value) -> Content) {
        self.value = value
        self.content = content
        _shown = State(initialValue: value)
    }

    var body: some View {
        ZStack {
            content(shown)
            if isMoving {
                cover.transition(.identity)
            }
        }
        .allowsHitTesting(!isMoving)
        .haptic(.impact(weight: .medium), trigger: landings)
        .task(id: Trigger(value: value)) { await deal() }
    }

    @ViewBuilder private var cover: some View {
        if reduceMotion {
            Theme.cardBack
                .opacity(1 - abs(progress - 1))
                .ignoresSafeArea()
        } else {
            DealtCards(progress: progress)
        }
    }

    private func deal() async {
        if value != shown {
            if !isMoving || progress > 1 { progress = 0 }
            isMoving = true
            // One frame with an empty table, so the first card has a start.
            try? await Task.sleep(for: Motion.frame)
            await move(to: 1, with: Motion.cover)
            guard !Task.isCancelled else { return }
            landings += 1
            // The covered frame is on screen before the slow part: building the new screen.
            try? await Task.sleep(for: Motion.frame)
            shown = value
            try? await Task.sleep(for: Motion.coverHolds)
        }
        // A deal that was replaced on its way leaves the cards to the next one.
        guard isMoving, !Task.isCancelled else { return }
        await move(to: 2, with: Motion.sweep)
        guard !Task.isCancelled else { return }
        isMoving = false
    }

    /// Returns when the movement has ended on screen, not when it should have.
    private func move(to target: Double, with animation: Animation) async {
        await withCheckedContinuation { continuation in
            withAnimation(Motion.reduced(animation, reduceMotion: reduceMotion)) {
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
