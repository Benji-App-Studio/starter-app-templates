import SwiftUI

/// The one primary action on a screen: an ink block, like the label's heavy bar.
/// Same height and place everywhere it appears; at large text sizes the title scales down to fit
/// rather than growing the block.
struct PrimaryButton: View {
    let title: String
    /// An optional symbol before the title, like the plus on "Log food".
    var systemImage: String?
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Label {
                    Text(title)
                } icon: {
                    if let systemImage {
                        Image(systemName: systemImage)
                            .fontWeight(.heavy)
                    }
                }
                    .labelStyle(PrimaryLabelStyle(showsIcon: systemImage != nil))
                    .font(Theme.Typeface.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, Theme.Spacing.md)
                    .contentTransition(.opacity)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(Theme.onInk)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(Theme.onInk)
            .background(Theme.ink, in: .rect(cornerRadius: Theme.Radius.control))
            .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
        .animation(Motion.step, value: title)
    }
}
