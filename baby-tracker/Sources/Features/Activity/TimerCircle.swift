import SwiftUI

/// Takes the "+" spot on a card header while that card's timer runs: an apricot circle with a stopwatch
/// that breathes softly. Tapping it opens the running timer.
struct TimerCircle: View {
    let label: String
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pulse = false

    var body: some View {
        Button(action: action) {
            Image(systemName: "stopwatch")
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(Theme.onApricot)
                .frame(width: Theme.Size.plusButton, height: Theme.Size.plusButton)
                .background(Theme.apricot, in: .circle)
                .background {
                    Circle()
                        .fill(Theme.apricot.opacity(0.3))
                        .scaleEffect(pulse ? 1.3 : 1)
                        .opacity(pulse ? 0 : 1)
                }
                .shadow(color: Theme.ink.opacity(0.18), radius: 4, y: 2)
                .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
        .accessibilityHint("Opens the running timer")
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(Motion.pulse) { pulse = true }
        }
    }
}
