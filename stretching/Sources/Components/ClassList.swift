import SwiftUI

/// Classes under each other in one rounded card.
struct ClassList: View {
    let classes: [StretchClass]
    var source = "list"

    var body: some View {
        LazyVStack(spacing: 0) {
            ForEach(classes) { item in
                ClassRow(item: item, showsSchedule: true, source: source)
                    .padding(.vertical, Theme.Spacing.xs)
                if item.id != classes.last?.id {
                    Divider().overlay(Theme.hairline)
                }
            }
        }
        .padding(.vertical, -Theme.Spacing.xxs)
        .card(padding: Theme.Spacing.sm)
    }
}
