import SwiftUI

/// The pages between the paywall and the app. A buyer sees "Welcome to Pro", the "PRO" splash and the
/// Pro tour (ending on "Your trial has started" when the purchase started one); someone who closed the
/// paywall skips straight to "Welcome, name". Both end on "Your first 30 days", whose button sets
/// `welcomeDone`. The parts of each page slide on as in onboarding; the button stays pinned.
struct WelcomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(PaywallConfig.trialStartedKey) private var trialDays = 0
    /// Decided once on appear, so a later change to `entitled` cannot reroute the pages.
    @State private var step: WelcomeStage?

    var body: some View {
        ZStack {
            if let step {
                TurningPages(step: step, isForward: true) { step in
                    page(step)
                }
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
                ActionDock(title: title, isClear: true, action: advance)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
            }
        }
        .background { HeroBackdrop() }
        .animation(Motion.reduced(Motion.dockUp, reduceMotion: reduceMotion), value: step?.buttonTitle == nil)
        .environment(\.colorScheme, .dark)
        .onAppear {
            guard step == nil else { return }
            step = model.entitled ? .celebration : .name
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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
        case .splash: next = .tour(.ranks)
        case .tour(let page): next = page.next(includesTrial: trialDays > 0).map(WelcomeStage.tour) ?? .name
        case .name: next = .firstDays
        case .firstDays: next = nil
        }
        if let next {
            self.step = next
        } else {
            model.welcomeDone = true
        }
    }
}
