import SwiftUI

/// A white rounded group of menu rows with hairlines between them.
struct MenuGroup<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { subviews in
                ForEach(subviews) { subview in
                    subview
                    if subview.id != subviews.last?.id {
                        Divider().padding(.leading, Theme.Spacing.md + Theme.Size.icon + Theme.Spacing.sm)
                    }
                }
            }
        }
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
    }
}
