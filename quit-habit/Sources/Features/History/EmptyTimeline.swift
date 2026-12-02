import SwiftUI

/// The runs strip before there is a run: the bare track with the start waiting as a gold marker.
struct EmptyTimeline: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Capsule()
                .fill(Theme.sunken)
                .frame(height: Theme.Size.timeline)
                .overlay(alignment: .leading) {
                    TrailNode(state: .next)
                }
            Text("Each run shows here as a green stretch, with a cut where a slip ended it.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
