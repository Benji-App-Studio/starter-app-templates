import SwiftUI

/// The dashed empty state: "You don't have any … for this time period. Tap to add one."
struct EmptyLineCard: View {
    let text: String
    var color: Color = Theme.positive
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "plus")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(color, in: .circle)
                    .accessibilityHidden(true)
                Text(text)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .dashedCard()
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
