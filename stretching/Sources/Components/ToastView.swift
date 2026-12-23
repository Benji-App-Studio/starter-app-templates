import SwiftUI

/// A short confirmation at the bottom, like "Added to your schedule". Fades after a moment and is
/// announced to VoiceOver.
struct ToastView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            if let text = model.toast {
                Label(text, systemImage: "checkmark.circle.fill")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.ink, in: .capsule)
                    .padding(.bottom, 96)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    .task(id: text) {
                        AccessibilityNotification.Announcement(text).post()
                        try? await Task.sleep(for: Motion.toast)
                        model.toast = nil
                    }
            }
        }
        .animation(Motion.step, value: model.toast)
        .sensoryFeedback(.success, trigger: model.toast) { _, new in new != nil }
        .allowsHitTesting(false)
    }
}
