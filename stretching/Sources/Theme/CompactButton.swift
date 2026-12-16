import SwiftUI

/// A short filled button that sits under the answers it confirms, such as Continue under the birth
/// date wheel in the chat. The full-width `PrimaryButton` stays the one action of a whole screen.
struct CompactButton: View {
    let title: String
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.xl + Theme.Spacing.xxs)
                .frame(minHeight: Theme.Size.optionHeight)
                .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.option))
                .opacity(isEnabled ? 1 : 0.4)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
        .animation(Motion.quick, value: isEnabled)
    }
}
