import SwiftUI

/// A quieter action next to or under the primary one: ink text on a hairline outline.
struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget + Theme.Spacing.xxs)
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(Theme.ink.opacity(Theme.Opacity.outline), lineWidth: Theme.Size.hairline)
                }
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
