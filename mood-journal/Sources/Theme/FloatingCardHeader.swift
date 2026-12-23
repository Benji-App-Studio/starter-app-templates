import SwiftUI

/// A floating card's centred title, with an optional pencil at the top right.
struct FloatingCardHeader: View {
    let title: String
    let edit: (() -> Void)?

    var body: some View {
        Text(title)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Theme.Size.tapTarget + Theme.Spacing.xs)
            .accessibilityAddTraits(.isHeader)
            .overlay(alignment: .topTrailing) {
                if let edit {
                    Button(action: edit) {
                        Image(systemName: "pencil")
                            .font(.system(.footnote, weight: .bold))
                            .foregroundStyle(Theme.plum)
                            .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                            .background(Theme.plumTint, in: .circle)
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Edit feelings")
                    .padding(.trailing, Theme.Spacing.xs)
                    .offset(y: -Theme.Spacing.xs)
                }
            }
    }
}
