import SwiftUI

/// A titled horizontal row of class cards, with an optional "see all" link.
struct ClassStrip: View {
    let title: String
    let classes: [StretchClass]
    var seeAll: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            if let seeAll {
                NavigationLink(value: ClassListRoute(title: title, classIDs: classes.map(\.id))) {
                    SectionHeaderLabel(title: title, action: seeAll)
                }
                .buttonStyle(PressStyle())
            } else {
                SectionHeader(title: title)
            }
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: Theme.Spacing.md) {
                    ForEach(classes) { item in
                        ClassCard(item: item, source: title)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollIndicators(.hidden)
            .contentMargins(.horizontal, Theme.Spacing.gutter, for: .scrollContent)
            .padding(.horizontal, -Theme.Spacing.gutter)
        }
    }
}
