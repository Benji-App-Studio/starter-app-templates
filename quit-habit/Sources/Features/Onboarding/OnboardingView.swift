import SwiftData
import SwiftUI

/// Onboarding: one page at a time over the morning sky, Back popping the visited path.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var flow = OnboardingFlow()

    var body: some View {
        OnboardingPage(flow: flow, finish: finish)
            .id(flow.step)
            .transition(Motion.transition(reduceMotion: reduceMotion))
            .frame(maxHeight: .infinity)
            // An inset rather than a row above, so each page's own sky and hills run up behind Back.
            .safeAreaInset(edge: .top, spacing: 0) {
                if flow.step.allowsBack {
                    OnboardingTopBar(flow: flow)
                }
            }
            .background { SkyBackground() }
        .animation(Motion.reduced(Motion.step, reduceMotion: reduceMotion), value: flow.step)
        .sensoryFeedback(.selection, trigger: flow.path.count)
    }

    /// Saves the answers, marks goals that are already reached as seen, and opens the app.
    private func finish() {
        var profile = flow.draft
        profile.joinedAt = .now
        model.profile = profile
        let trophies = (try? context.fetchCount(FetchDescriptor<TrophyUnlock>())) ?? 0
        let math = Tally.math(profile: profile, slips: [], substitutes: [], now: .now)
        let snapshot = Tally.snapshot(math: math, cravings: [], checkIns: 0, breaths: 0, articles: 0, trophies: trophies)
        model.seenGoals = Set(GoalBook.reached(in: snapshot).map(\.id))
        model.showsAvatarTip = true
        model.onboardingDone = true
    }
}
