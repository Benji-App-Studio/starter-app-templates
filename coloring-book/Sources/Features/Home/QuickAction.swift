import SwiftUI

/// One of the four white pills at the top of Home.
struct QuickAction: View {
    let title: String
    let systemImage: String
    var showsChevron = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: systemImage)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(minWidth: 24)
                Text(title)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                if showsChevron {
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton - 4)
            .background(Theme.surface, in: .capsule)
            .overlay { Capsule().strokeBorder(Theme.hairline) }
        }
        .buttonStyle(PressStyle())
    }
}
