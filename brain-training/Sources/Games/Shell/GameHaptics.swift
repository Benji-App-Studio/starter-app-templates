import SwiftUI

/// Every haptic a round plays, tied to the runner's state: right and wrong answers, the 3-2-1,
/// ten seconds left, a lost heart, a level up and a new best. Off when "Game haptics" is off.
struct GameHaptics: ViewModifier {
    let runner: GameRunner
    let isNewBest: Bool
    let isOn: Bool

    func body(content: Content) -> some View {
        content
            .sensoryFeedback(trigger: runner.feedback) { _, new in
                guard isOn, let new else { return nil }
                return new.isCorrect ? .success : .error
            }
            .sensoryFeedback(trigger: runner.countdown) { _, _ in
                isOn && runner.phase == .countdown ? .impact(weight: .light) : nil
            }
            .sensoryFeedback(trigger: runner.isLowOnTime) { _, low in
                isOn && low && runner.phase == .playing ? .warning : nil
            }
            .sensoryFeedback(trigger: runner.lives) { old, new in
                isOn && new < old ? .warning : nil
            }
            .sensoryFeedback(trigger: runner.level) { old, new in
                isOn && new > old ? .increase : nil
            }
            .sensoryFeedback(trigger: runner.phase) { _, phase in
                isOn && phase == .ended && isNewBest ? .success : nil
            }
    }
}
