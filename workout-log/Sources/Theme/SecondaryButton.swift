import SwiftUI

/// The outlined companion of `PrimaryButton` ("I already use Setlog", "Maybe later").
struct SecondaryButton: View {
    let title: String
    var systemImage: String?
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .accessibilityHidden(true)
                }
                Text(title.uppercased())
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.button)
            }
            .font(Theme.Typeface.button)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Theme.Size.primaryButton - Theme.Size.buttonLip)
            .contentShape(.rect)
        }
        .buttonStyle(RaisedButtonStyle(face: Theme.surface, lip: Theme.hairline, isEnabled: isEnabled))
        .disabled(!isEnabled)
        .accessibilityLabel(title)
    }
}
