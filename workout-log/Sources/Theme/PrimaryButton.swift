import SwiftUI

/// The full-width raised button pinned at the bottom of onboarding, the paywall and sheets.
/// Titles are shown uppercase, like the reference's NEXT and LET'S GO.
struct PrimaryButton: View {
    let title: String
    var systemImage: String?
    var isLoading = false
    var isEnabled = true
    var face: Color = Theme.accent
    var lip: Color = Theme.accentLip
    var ink: Color = Theme.onAccent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                HStack(spacing: Theme.Spacing.xs) {
                    if let systemImage {
                        Image(systemName: systemImage)
                            .accessibilityHidden(true)
                    }
                    Text(title.uppercased())
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Fit.button)
                        .contentTransition(.opacity)
                }
                .font(Theme.Typeface.button)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .tint(ink)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.primaryButton - Theme.Size.buttonLip)
            .foregroundStyle(ink)
            .contentShape(.rect)
        }
        .buttonStyle(RaisedButtonStyle(face: face, lip: lip, isEnabled: isEnabled && !isLoading))
        .disabled(!isEnabled || isLoading)
        .accessibilityLabel(title)
        .animation(Motion.quick, value: isEnabled)
    }
}
