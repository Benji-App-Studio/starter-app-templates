import SwiftUI

/// The buttons under each craving stage, pinned to the bottom.
struct CravingActions: View {
    let stage: CravingStage
    let isSaving: Bool
    let onBreathe: () -> Void
    let onLog: () -> Void
    let onStop: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            switch stage {
            case .trigger:
                PrimaryButton(title: "Breathe for a minute", systemImage: "wind", action: onBreathe)
                QuietButton(title: "Just log it", action: onLog)
            case .breathing:
                QuietButton(title: "Stop", action: onStop)
            case .done:
                PrimaryButton(title: "It passed", systemImage: "checkmark", isLoading: isSaving, action: onLog)
                QuietButton(title: "Breathe again", action: onBreathe)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xxs)
        .animation(Motion.step, value: stage)
    }
}
