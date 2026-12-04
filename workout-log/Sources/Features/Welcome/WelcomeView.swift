import SwiftUI

/// The pages between the paywall and the app. A buyer sees "Welcome to Pro", the "PRO" splash and the
/// Pro tour (ending on "Your trial has started" when the purchase started one); someone who closed the
/// paywall skips straight to "Welcome, name". Both end on "Your first 30 days", whose button sets
/// `welcomeDone`. Same chrome as onboarding: pages change in place, the button stays pinned.
struct WelcomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(PaywallConfig.trialStartedKey) private var trialDays = 0
    /// Decided once on appear, so a later change to `entitled` cannot reroute the pages.
    @State private var step: WelcomeStage?

    var body: some View {
        ZStack {
            if let step {
                if step.isHero {
                    HeroBackdrop()
                        .transition(.opacity)
                } else {
                    Theme.background
                        .ignoresSafeArea()
                        .transition(.opacity)
                }
                page(step)
                    .id(step)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .top, spacing: 0) {
            if case .tour(let page) = step {
                ProTourProgress(current: page)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let title = step?.buttonTitle {
                ActionDock(title: title, action: advance)
            }
        }
        .environment(\.colorScheme, step?.isHero == false ? colorScheme : .dark)
        .onAppear {
            guard step == nil else { return }
            step = model.entitled ? .celebration : .name
        }
    }

    @ViewBuilder
    private func page(_ step: WelcomeStage) -> some View {
        switch step {
        case .celebration:
            ProCelebration(onFinish: advance)
        case .splash:
            ProSplash()
        case .tour(let page):
            ProTourContent(page: page)
        case .name:
            WelcomeNamePage()
        case .firstDays:
            FirstDaysPage()
        }
    }

    private func advance() {
        guard let step else { return }
        let next: WelcomeStage?
        switch step {
        case .celebration: next = .splash
        case .splash: next = .tour(.adFree)
        case .tour(let page): next = page.next(includesTrial: trialDays > 0).map(WelcomeStage.tour) ?? .name
        case .name: next = .firstDays
        case .firstDays: next = nil
        }
        if let next {
            withAnimation(Motion.step) { self.step = next }
        } else {
            model.welcomeDone = true
        }
    }
}
