import SwiftUI

/// Slides an earned achievement in from the top, holds it, then shows the next one queued. Lives
/// above every sheet's parent so it shows after a game or self-check too.
struct AchievementToastHost: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let toast = model.toast {
                AchievementToastView(achievement: toast.achievement)
                    .id(toast.id)
                    .transition(Motion.bannerTransition(reduceMotion: reduceMotion))
                    .task(id: toast.id) {
                        try? await Task.sleep(for: .seconds(2.6))
                        model.showNextToast()
                    }
                    .onTapGesture { model.showNextToast() }
            }
        }
        .motion(Motion.screen, value: model.toast)
        .sensoryFeedback(.success, trigger: model.toast) { _, new in new != nil }
    }
}
