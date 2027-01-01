import SwiftUI

/// A savings account as an envelope that fills up. At the goal it shuts and red wax is pressed on it.
struct SavingsEnvelope: View {
    let account: Account
    var place = 0

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @State private var level = 0.0
    @State private var flap = 1.0
    @State private var pressed = 0.0
    @State private var isOut = false
    @State private var presses = 0

    private var isReached: Bool { (account.progress ?? 0) >= 1 }
    private var target: Double {
        if let progress = account.progress { return account.balance > 0 ? max(progress, 0.1) : 0 }
        return account.balance > 0 ? 0.6 : 0
    }

    var body: some View {
        EnvelopeView(tint: Theme.color(3), level: level, flap: flap)
            .overlay {
                GeometryReader { proxy in
                    WaxSeal(pressed: pressed)
                        .frame(width: proxy.size.width * 0.25)
                        .position(x: proxy.size.width / 2, y: proxy.size.width * 0.68)
                }
            }
            .onAppear {
                guard !isOut else { return }
                isOut = true
                if isReached || reduceMotion { settle() } else {
                    withAnimation(Motion.notes.delay(0.12 + Double(place) * Motion.wave)) { level = target }
                }
            }
            .onChange(of: target) { old, _ in
                guard !reduceMotion else { return settle() }
                Task {
                    // The editor has to be gone before something may happen here.
                    try? await Task.sleep(for: Motion.editorCloses)
                    if isReached, old < 1 { seal() } else { withAnimation(Motion.notes) { settle() } }
                }
            }
            .sensoryFeedback(.impact(weight: .heavy), trigger: presses) { _, _ in model.haptics }
    }

    private func settle() {
        level = isReached ? 0 : target
        flap = isReached ? -1 : 1
        pressed = isReached ? 1 : 0
    }

    /// Full to the top, down into it, the flap over it, and the seal.
    private func seal() {
        withAnimation(Motion.notes) { level = 1 } completion: {
            withAnimation(.smooth(duration: 0.4)) { level = 0 }
            withAnimation(Motion.flap.delay(0.3)) { flap = -1 }
            withAnimation(.timingCurve(0.6, 0, 0.9, 0.6, duration: 0.26).delay(0.8)) { pressed = 1 } completion: { presses += 1 }
        }
    }
}
