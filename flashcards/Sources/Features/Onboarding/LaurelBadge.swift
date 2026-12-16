import SwiftUI

/// A short fact between two laurel branches, as on the welcome screen.
struct LaurelBadge: View {
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: "laurel.leading")
            VStack(spacing: 0) {
                Text(title)
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(Theme.muted)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            Image(systemName: "laurel.trailing")
        }
        .font(.title2)
        .foregroundStyle(Theme.muted.opacity(0.7))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(detail)")
    }
}
