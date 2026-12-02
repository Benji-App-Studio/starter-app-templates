import SwiftUI

/// The one primary action on a screen: ink on paper in light, paper on ink in dark, so the mood
/// colours stay the only colour on the page. Same height and place everywhere it appears.
struct PrimaryButton: View {
    let title: String
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, Theme.Spacing.md)
                    .contentTransition(.opacity)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(Theme.paper)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(Theme.paper)
            .background(Theme.ink, in: .rect(cornerRadius: Theme.Radius.control))
            .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
        }
        .buttonStyle(PressStyle())
        // The button's height never changes, so its label stops growing at the second accessibility size.
        .dynamicTypeSize(...Theme.Size.fixedControlType)
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
        .animation(Motion.quick, value: title)
    }
}
