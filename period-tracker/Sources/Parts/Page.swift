import SwiftUI

/// Calendar, Herbarium and Me: a title and cards on the ground of the page.
struct Page<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                PageTitle(title)
                content
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Size.tabBar + 64)
        }
        .scrollIndicators(.hidden)
        .scrollEdgeEffectHidden(true, for: .bottom)
        .background(Theme.page.ignoresSafeArea())
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }
}

struct PageTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(Theme.Typeface.display).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
    }
}

/// The name of a card, in the same place on every page.
struct CardTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(Theme.Typeface.heading).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
    }
}
