import SwiftUI

/// The soft paywall: after onboarding, and again whenever a locked page or brush is tapped.
/// The X closes it (`onClose`); free pages and brushes stay usable. After a purchase that starts a
/// trial it turns into the trial timeline before it closes. With a RevenueCat key and
/// `PaywallConfig.style == .revenueCat`, the dashboard paywall is shown instead.
struct PaywallView: View {
    let onClose: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var showsTrialStarted: Bool { model.entitled && model.pendingTrialDays > 0 }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            if showsTrialStarted {
                TrialStartedView(days: model.pendingTrialDays) {
                    model.pendingTrialDays = 0
                    onClose()
                }
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else if store.showsDashboardPaywall {
                DashboardPaywall(onClose: onClose)
            } else {
                CustomPaywall(onClose: onClose)
                    .transition(.opacity)
            }
        }
        .animation(Motion.step, value: showsTrialStarted)
        .sensoryFeedback(.success, trigger: model.entitled) { old, new in !old && new }
    }
}
