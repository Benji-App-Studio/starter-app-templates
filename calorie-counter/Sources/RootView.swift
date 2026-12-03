import SwiftUI

/// Picks the one screen the app shows from the funnel stage: quiz, paywall, wheel, offer, the welcome
/// screens, then the app. Screens never navigate to each other; they change `AppModel.funnel` and
/// this view crossfades.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            switch model.funnel {
            case .quiz: OnboardingView().transition(.opacity)
            case .paywall: PaywallView().transition(.opacity)
            case .wheel: WheelView().transition(.opacity)
            case .offer: OfferView().transition(.opacity)
            case .notifications: NotificationPrimer().transition(.opacity)
            case .dailyGoal: DailyGoalView().transition(.opacity)
            case .firstMeal: FirstMealView().transition(.opacity)
            case .app: MainView().transition(.opacity)
            }
        }
        .animation(Motion.screen, value: model.funnel)
        .sensoryFeedback(trigger: model.entitled) { old, new in !old && new ? .success : nil }
        .preferredColorScheme(model.appearance.colorScheme)
        .tint(Theme.ink)
    }
}
