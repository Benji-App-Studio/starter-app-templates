import SwiftUI

/// "You'll go from… Intermediate to Advanced."
struct LevelCard: View {
    let from: String
    let to: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("You'll go from...")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Theme.Spacing.sm) { pills(arrow: "arrow.right") }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) { pills(arrow: "arrow.down") }
            }
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("You'll go from \(from) to \(to)")
    }

    @ViewBuilder private func pills(arrow: String) -> some View {
        Text(from)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.tapTarget)
            .background(Theme.well, in: .capsule)
        Image(systemName: arrow)
            .font(.body.weight(.semibold))
            .foregroundStyle(Theme.muted)
        Text(to)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.onAccent)
            .padding(.horizontal, Theme.Spacing.md)
            .frame(minHeight: Theme.Size.tapTarget)
            .background(Theme.accent, in: .capsule)
    }
}
