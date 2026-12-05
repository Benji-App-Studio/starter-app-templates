import SwiftUI

/// A white rounded block of form rows separated by hairlines, the shape every log sheet uses.
struct FormGroup<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { subviews in
                ForEach(Array(subviews.enumerated()), id: \.offset) { index, subview in
                    if index > 0 {
                        Divider().overlay(Theme.hairline).padding(.leading, Theme.Spacing.md)
                    }
                    subview
                }
            }
        }
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
    }
}
