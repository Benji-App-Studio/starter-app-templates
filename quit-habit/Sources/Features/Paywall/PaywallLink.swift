import SwiftUI

struct PaywallLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.caption.weight(.medium))
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.label)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.linksRow)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
