import SwiftUI

/// End fast and Edit start time. Ending early is a quiet glass button; once the goal is reached
/// it becomes the dawn-tinted primary.
struct RunningActions: View {
    let reached: Bool
    let onEnd: () -> Void
    let onEditStart: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ZStack {
                if reached {
                    PrimaryButton(title: "End fast", action: onEnd)
                        .transition(.opacity)
                } else {
                    Button(action: onEnd) {
                        Text("End fast early")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.Size.primaryButton)
                            .contentShape(.capsule)
                            .glassEffect(.regular.interactive(), in: .capsule)
                    }
                    .buttonStyle(.plain)
                    .transition(.opacity)
                }
            }
            .animation(Motion.step, value: reached)

            Button(action: onEditStart) {
                Text("Edit start time")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity)
                    .frame(height: Theme.Size.linksRow)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
    }
}
