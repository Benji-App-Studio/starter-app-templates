import SwiftUI

/// Strips the system list chrome so a `List` row reads as a line printed on the label:
/// paper background, the screen gutter, no system separator (rows draw their own rules).
struct LabelRowModifier: ViewModifier {
    var top: CGFloat = 0
    var bottom: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .listRowInsets(EdgeInsets(top: top, leading: Theme.Spacing.gutter, bottom: bottom, trailing: Theme.Spacing.gutter))
            .listRowSeparator(.hidden)
            .listRowBackground(Theme.paper)
    }
}

extension View {
    func labelRow(top: CGFloat = 0, bottom: CGFloat = 0) -> some View {
        modifier(LabelRowModifier(top: top, bottom: bottom))
    }
}
