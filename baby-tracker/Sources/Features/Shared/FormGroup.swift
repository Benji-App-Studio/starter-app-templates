import SwiftUI

/// A rounded card of rows separated by hairlines, the shape every list, form and log sheet uses. It keeps
/// clear of the screen's edges: the page around it brings the gutter.
struct FormGroup<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { subviews in
                ForEach(subviews) { subview in
                    if subview.id != subviews.first?.id {
                        Rectangle()
                            .fill(Theme.hairline)
                            .frame(height: 1)
                            .padding(.horizontal, Theme.Spacing.lg)
                            .accessibilityHidden(true)
                    }
                    subview
                }
            }
        }
        .frame(maxWidth: .infinity)
        .background(Theme.surface)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
    }
}
