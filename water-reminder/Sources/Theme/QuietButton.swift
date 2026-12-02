import SwiftUI

/// A second-level action: the accent's ink in a hairline capsule, 44 pt tall. Never competes with
/// the ink primary button.
struct QuietButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(Theme.accentInk)
                .lineLimit(1)
                .minimumScaleFactor(Theme.Scale.line)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.hit)
                .overlay {
                    Capsule().strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                }
                .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
    }
}
