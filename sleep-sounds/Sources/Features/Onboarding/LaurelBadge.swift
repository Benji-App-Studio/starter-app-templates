import SwiftUI

/// A short fact between two laurel branches: the honest stand-in for press logos.
struct LaurelBadge: View {
    let value: String
    let label: String

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: "laurel.leading")
            VStack(spacing: 0) {
                Text(value)
                    .font(Theme.Typeface.cardTitle)
                    .foregroundStyle(Theme.onSky)
                Text(label)
                    .font(Theme.Typeface.caption2)
                    .foregroundStyle(Theme.onSkySecondary)
            }
            .fixedSize()
            Image(systemName: "laurel.trailing")
        }
        .font(.title)
        .foregroundStyle(Theme.moon.opacity(0.9))
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) \(label)")
    }
}
