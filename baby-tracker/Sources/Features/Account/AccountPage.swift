import SwiftUI

/// The scrolling page every account screen sits on: oat background, gutter margins and edge-to-edge
/// row groups. Sub-screens get a small inline title; the root draws its own large serif title.
struct AccountPage<Content: View>: View {
    let title: String
    var showsLargeTitle = false
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if showsLargeTitle {
                    Text(title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .padding(.top, Theme.Spacing.xs)
                        .padding(.bottom, Theme.Spacing.md)
                        .accessibilityAddTraits(.isHeader)
                }
                content
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
            .environment(\.formBleeds, true)
        }
        .background(Theme.background)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(showsLargeTitle ? .hidden : .visible, for: .navigationBar)
    }
}
