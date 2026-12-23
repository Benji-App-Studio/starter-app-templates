import SwiftUI

/// The quieter half of a pair ("No" beside "Yes"): same height as the primary button, white
/// with a hairline capsule.
struct OutlineButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.lg)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.primaryButton)
                .background(Theme.surface, in: .capsule)
                .overlay { Capsule().strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.selected) }
                .contentShape(.capsule)
        }
        .buttonStyle(PrimaryPressStyle())
    }
}
