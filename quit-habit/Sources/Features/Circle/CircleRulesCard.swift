import SwiftUI

struct CircleRulesCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Art beside the text; art above it at accessibility sizes so the text keeps the full width.
    private var layout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.md))
    }

    var body: some View {
        layout {
            Art.circleCampfire.image
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.exploreArt)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Circle rules")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text("Be kind to yourself. Write what's true for you today. Every post stays on this iPhone.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
        }
        .card(fill: Theme.accentWash)
    }
}
