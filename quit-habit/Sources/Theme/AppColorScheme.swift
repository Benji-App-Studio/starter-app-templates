import SwiftUI

/// Applies the theme chosen in Settings. Presented covers keep the scheme they opened with, so
/// each one applies it too; in Automatic mode a cover takes the scheme its presenter resolved,
/// because a nil preference does not repaint a cover that is already on screen.
struct AppColorScheme: ViewModifier {
    @Environment(AppModel.self) private var model
    var presenterScheme: ColorScheme?

    func body(content: Content) -> some View {
        content.preferredColorScheme(model.appearance.colorScheme ?? presenterScheme)
    }
}

extension View {
    /// - Parameter presenterScheme: pass the presenting view's `colorScheme` for a cover; leave nil at the root.
    func appColorScheme(presenterScheme: ColorScheme? = nil) -> some View {
        modifier(AppColorScheme(presenterScheme: presenterScheme))
    }
}
