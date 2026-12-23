import SwiftUI

/// A big value between two pink laurels, with a label under it.
struct ProofPoint: View {
    let value: String
    let label: String

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: "laurel.leading")
            VStack(spacing: 0) {
                Text(value)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                Text(label)
                    .font(Theme.Typeface.small)
                    .foregroundStyle(Theme.ink)
            }
            Image(systemName: "laurel.trailing")
        }
        .font(.title)
        .foregroundStyle(Theme.accent.opacity(0.7))
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(value) \(label)")
    }
}
