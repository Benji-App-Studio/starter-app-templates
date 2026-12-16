import SwiftUI

/// The app's main action: a navy capsule with a short bold label (GET STARTED, DONE).
/// `tint` swaps the navy for a colour, as on the add sheet's "+ WATER".
struct PillButton: View {
    let title: String
    var systemImage: String?
    var tint: Color = Theme.button
    var foreground: Color = Theme.onButton
    var isLoading = false
    var isEnabled = true
    var expands = false
    var height: CGFloat = Theme.Size.pillButton
    var font: Font = Theme.Typeface.button
    var tracking: CGFloat = 0.4
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Label {
                    Text(title)
                } icon: {
                    if let systemImage { Image(systemName: systemImage) }
                }
                .labelStyle(PillLabelStyle(showsIcon: systemImage != nil))
                .font(font)
                .tracking(tracking)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(Theme.Scale.line)
                .opacity(isLoading ? 0 : 1)
                if isLoading { ProgressView().tint(foreground) }
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .frame(minWidth: 120, maxWidth: expands ? .infinity : nil)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: height)
            .foregroundStyle(foreground)
            .background(tint, in: .capsule)
            .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
