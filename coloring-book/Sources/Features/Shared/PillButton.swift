import SwiftUI

/// The rounded pill used for every main action. It is at least `Theme.Size.primaryButton` tall and
/// grows to two lines at the largest text sizes instead of clipping.
struct PillButton: View {
    let title: String
    var systemImage: String?
    var isLoading = false
    var isEnabled = true
    /// Fills the width it is given. Off for the short pills that sit on their own.
    var expands = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                HStack(spacing: Theme.Spacing.xs) {
                    if let systemImage {
                        Image(systemName: systemImage)
                    }
                    Text(title)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.8)
                }
                .font(Theme.Typeface.headline)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView().tint(Theme.onAccent)
                }
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: expands ? .infinity : nil, minHeight: Theme.Size.primaryButton)
            .foregroundStyle(Theme.onAccent)
            .background(Theme.accent, in: .rect(cornerRadius: Theme.Size.primaryButton / 2))
            .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled || isLoading)
        .animation(Motion.quick, value: isEnabled)
    }
}
