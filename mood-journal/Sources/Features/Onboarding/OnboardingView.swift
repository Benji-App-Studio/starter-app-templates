import SwiftData
import SwiftUI

/// Runs the onboarding pages one after another, saves the first mood card and hands over to the
/// paywall. Every page after the welcome has a way back; answers stay as they were.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = OnboardingStep.welcome
    /// Which swipe card is on top, for the dots.
    @State private var cardIndex = 0
    /// The first check-in, saved when the onboarding ends.
    @State private var mood: Int?

    var body: some View {
        VStack(spacing: 0) {
            if step != .welcome {
                backRow
                    .transition(.opacity)
            }
            ZStack {
                page
                    .id(step)
                    .transition(.asymmetric(insertion: .identity, removal: AnyTransition(LeaveTransition())))
                    .environment(\.onboardingDots, dots)
            }
            .frame(maxHeight: .infinity)
        }
        .dynamicTypeSize(...Theme.Size.pinnedPageType)
        // One footer for all pages: it stays while the pages change in front of it.
        .background(alignment: .bottom) { CloudFooter() }
        .paperBackground()
        .animation(Motion.respecting(reduceMotion, Motion.step), value: step)
        .sensoryFeedback(.selection, trigger: step)
    }

    @ViewBuilder
    private var page: some View {
        switch step {
        case .welcome: WelcomeStep(next: next)
        case .profile: ProfileStep(next: next)
        case .mood: MoodStep(mood: $mood, next: next)
        case .age: AgeStep(next: next)
        case .tests: SwipeTestsStep(index: $cardIndex, next: next)
        case .value: ValueStep(next: next)
        case .notify: NotifyStep(next: next)
        case .guide: TrialGuideStep(next: next)
        case .reminder: TrialReminderStep(next: next)
        }
    }

    private var backRow: some View {
        HStack {
            Button(action: back) {
                Image(systemName: "chevron.left")
                    .font(.system(.body, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.xs)
    }

    private var pages: [OnboardingStep] { OnboardingStep.pages(hasTrial: TrialInfo.days(store) > 0) }

    /// The swipe cards light one dot each, then every page after them one more.
    private var dots: OnboardingDots? {
        let cards = OnboardingConfig.swipeTests.count
        guard let first = pages.firstIndex(of: .tests), let here = pages.firstIndex(of: step), here >= first else { return nil }
        return OnboardingDots(count: cards + pages.count - first - 1, current: here == first ? cardIndex : cards + here - first - 1)
    }

    private func next() {
        if let following = pages.first(where: { $0.rawValue > step.rawValue }) {
            step = following
        } else {
            finish()
        }
    }

    private func back() {
        if step == .tests && cardIndex > 0 {
            cardIndex -= 1
        } else if let previous = pages.last(where: { $0.rawValue < step.rawValue }) {
            step = previous
        }
    }

    /// No streak screen here: it would open over the paywall. The day still counts.
    private func finish() {
        if let mood {
            context.insert(CheckIn(date: .now, mood: Mood(clamping: mood)))
            try? context.save()
        }
        model.onboardingDone = true
    }
}
