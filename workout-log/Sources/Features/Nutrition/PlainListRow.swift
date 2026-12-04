import SwiftUI

extension View {
    /// Strips the List chrome off a row: clear background, no separator, gutter insets. Lets a plain
    /// List look like the rest of the app while keeping swipe actions.
    func plainListRow() -> some View {
        listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: Theme.Spacing.xxs, leading: Theme.Spacing.gutter,
                                      bottom: Theme.Spacing.xxs, trailing: Theme.Spacing.gutter))
    }
}
