import SwiftUI

/// A rail's title with "View all" in a small grey capsule.
struct RailHeader: View {
    let title: String
    let route: Route

    var body: some View {
        // At large text sizes "View all" drops under the title so the title never breaks mid-word.
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                heading.fixedSize()
                Spacer(minLength: Theme.Spacing.xs)
                viewAll
            }
            VStack(alignment: .leading, spacing: 0) {
                heading
                viewAll
            }
        }
    }

    private var heading: some View {
        Text(title)
            .font(Theme.Typeface.title2)
            .foregroundStyle(Theme.ink)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .accessibilityAddTraits(.isHeader)
    }

    private var viewAll: some View {
        Group {
            NavigationLink(value: route) {
                Text("View all")
                    .font(Theme.Typeface.caption.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.sm)
                    .padding(.vertical, Theme.Spacing.xs)
                    .background(Theme.track, in: .capsule)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("View all \(title)")
        }
    }
}
