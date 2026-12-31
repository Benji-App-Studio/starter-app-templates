import SwiftUI

/// The one primary action on a screen: a solid accent capsule, same height and place everywhere.
/// Disabled keeps the shape on the track colour; loading swaps the title for a spinner.
struct PrimaryButton: View {
    let title: String
    /// A small symbol before the title, such as a lock on an action that needs a subscription.
    var symbol: String?
    var isLoading = false
    var isEnabled = true
    var fill: Color = Theme.accent
    var ink: Color = Theme.onAccent
    /// A chevron at the trailing edge for "go forward" actions (onboarding's Continue).
    var showsChevron = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                HStack(spacing: Theme.Spacing.xs) {
                    if let symbol {
                        Image(systemName: symbol)
                            .font(.subheadline.weight(.semibold))
                            .contentTransition(.symbolEffect(.replace))
                            .accessibilityHidden(true)
                    }
                    Text(title)
                        .font(Theme.Typeface.headline)
                        .contentTransition(.interpolate)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView().tint(ink)
                }
            }
            .padding(.horizontal, showsChevron ? Theme.Spacing.section + Theme.Spacing.xs : Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .trailing) {
                if showsChevron && !isLoading {
                    Image(systemName: "chevron.right")
                        .font(.body.weight(.semibold))
                        .padding(.trailing, Theme.Spacing.lg)
                        .accessibilityHidden(true)
                }
            }
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(isEnabled ? ink : Theme.muted)
            .background(isEnabled ? fill : Theme.track, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(PrimaryPressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
