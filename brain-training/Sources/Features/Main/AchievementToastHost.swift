import SwiftUI

/// Shows the current achievement banner, sliding in from the top. Pure view: `AppModel` holds the
/// queue and the timer, so the tab view and the full-screen game, workout and self-check covers
/// can each place one and they stay in step.
struct AchievementToastHost: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let toast = model.toast {
                AchievementToastView(achievement: toast.achievement)
                    .id(toast.id)
                    .transition(Motion.bannerTransition(reduceMotion: reduceMotion))
                    .onTapGesture { model.showNextToast() }
            }
        }
        .motion(Motion.screen, value: model.toast)
    }
}
