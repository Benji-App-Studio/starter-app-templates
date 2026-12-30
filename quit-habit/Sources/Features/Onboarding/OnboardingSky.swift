import SwiftUI

/// The sky behind onboarding. Early and cloudy at the welcome, bright and clear at the end.
struct OnboardingSky: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let step: OnboardingStep

    /// How far along onboarding this step is, 0…1.
    private var share: Double {
        let steps = OnboardingStep.allCases
        return Double(steps.firstIndex(of: step) ?? 0) / Double(steps.count - 1)
    }

    private var walk: Double {
        // While the plan is made the camera walks on by itself.
        share * 9 + (step == .loader ? 0.9 : step == .paywall || step == .winningTrial ? 1.2 : 0)
    }

    var body: some View {
        SkyScene(
            haze: 0.52 - 0.40 * share,
            // Low behind the hills while there are answers to read.
            sun: step.showsHills ? 0.045 + 0.40 * share : 0.02,
            hills: step.showsHills ? 1 : 0.42,
            walk: walk,
            softness: step.showsHills ? 0 : 1
        )
        .ignoresSafeArea()
        .animation(Motion.reduced(step == .loader ? Motion.loaderFill : Motion.sky, reduceMotion: reduceMotion), value: step)
    }
}
