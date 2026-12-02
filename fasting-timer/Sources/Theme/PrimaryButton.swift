import SwiftUI

/// The one primary action on a screen: dawn-tinted Liquid Glass, same height and place everywhere.
/// White on tinted glass can wash out over the pale light sky or with Increase Contrast on, so
/// there the dawn blue sits solid under the label (white on the light accent is about 6:1).
struct PrimaryButton: View {
    let title: String
    /// Shown instead of the title when the title would not fit on one line at large text sizes.
    var shortTitle: String?
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var contrast

    private var needsSolidFill: Bool { isEnabled && (colorScheme == .light || contrast == .increased) }

    var body: some View {
        Button(action: action) {
            ZStack {
                ViewThatFits(in: .horizontal) {
                    Text(title)
                        .lineLimit(1)
                    Text(shortTitle ?? title)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .font(Theme.Typeface.headline)
                .contentTransition(.opacity)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(Theme.onAccent)
                }
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Size.primaryButton)
            .foregroundStyle(isEnabled ? Theme.onAccent : Theme.muted)
            .background(needsSolidFill ? Theme.accent : .clear, in: .capsule)
            .contentShape(.capsule)
            .glassEffect(.regular.tint(isEnabled ? Theme.accent : nil).interactive(), in: .capsule)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
