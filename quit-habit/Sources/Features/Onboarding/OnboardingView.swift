import SwiftData
import SwiftUI

/// Onboarding: a walk over the hills. One sky stands behind every page; each step the camera walks on,
/// the sun climbs and the clouds thin out, and the wind turns the page.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(CloudCurtain.self) private var curtain
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var flow = OnboardingFlow()

    var body: some View {
        ZStack {
            OnboardingPage(step: flow.step, flow: flow, finish: finish)
                .id(flow.step)
                .transition(GustTransition())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // A bar rather than a row above, so content that scrolls up under Back gets the system soft
        // edge instead of showing through.
        .safeAreaBar(edge: .top, spacing: 0) {
            if flow.step.allowsBack {
                OnboardingTopBar(flow: flow)
            }
        }
        .environment(\.stepForward, flow.movedForward)
        .animation(Motion.reduced(Motion.turn, reduceMotion: reduceMotion), value: flow.step)
        .background {
            OnboardingSky(step: flow.step)
        }
        .sensoryFeedback(.selection, trigger: flow.path.count)
    }

    /// Saves the answers, marks goals that are already reached as seen, and opens the app behind cloud.
    private func finish() {
        curtain.change {
            model.profile = flow.draft
            model.profile.joinedAt = .now
            model.markGoalsSeen(in: context)
            model.showsAvatarTip = true
            model.onboardingDone = true
        }
    }
}
