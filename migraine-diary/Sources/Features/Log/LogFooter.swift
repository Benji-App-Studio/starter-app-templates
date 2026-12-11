import SwiftUI

/// Back on the left, an optional middle pill (Skip, Still going, Review) and next on the right.
struct LogFooter: View {
    let canGoBack: Bool
    let middle: String?
    /// A word for the next button; an arrow when nil.
    let nextTitle: String?
    let nextEnabled: Bool
    let onBack: () -> Void
    let onMiddle: () -> Void
    let onNext: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.primaryButton, height: Theme.Size.primaryButton)
                    .background(Theme.well, in: .circle)
            }
            .buttonStyle(PressStyle())
            .opacity(canGoBack ? 1 : 0)
            .disabled(!canGoBack)
            .accessibilityLabel("Back")
            Spacer(minLength: 0)
            if let middle {
                Button(action: onMiddle) {
                    Text(middle)
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.lg)
                        .frame(minHeight: Theme.Size.tapTarget)
                        .background(Theme.well, in: .capsule)
                }
                .buttonStyle(PressStyle())
                .transition(.opacity)
            }
            Spacer(minLength: 0)
            Button(action: onNext) {
                Group {
                    if let nextTitle {
                        Text(nextTitle)
                            .font(Theme.Typeface.headline)
                            .padding(.horizontal, Theme.Spacing.xl)
                    } else {
                        Image(systemName: "arrow.right")
                            .font(Theme.Typeface.headline)
                            .frame(width: Theme.Size.primaryButton)
                    }
                }
                .foregroundStyle(Theme.onAccent)
                .frame(height: Theme.Size.primaryButton)
                .background(Theme.accent, in: .capsule)
            }
            .buttonStyle(PressStyle())
            .disabled(!nextEnabled)
            .accessibilityLabel(nextTitle ?? "Next")
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.sm)
        .motion(Motion.quick, value: middle)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
