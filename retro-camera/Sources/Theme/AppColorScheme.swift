import SwiftUI

/// Applies the theme chosen in Settings. Presented covers keep the scheme they opened with, so
/// each one applies it too; in Automatic mode a cover takes the scheme its presenter resolved,
/// because a nil preference does not repaint a cover that is already on screen.
struct AppColorScheme: ViewModifier {
    @Environment(AppModel.self) private var model
    var presenterScheme: ColorScheme?
    /// The onboarding, the camera and the editor are dark whatever the choice, with the status bar and tab bar.
    var isDarkroom = false

    func body(content: Content) -> some View {
        content.preferredColorScheme(isDarkroom ? .dark : model.appearance.colorScheme ?? presenterScheme)
    }
}

extension View {
    /// - Parameter presenterScheme: pass the presenting view's `colorScheme` for a cover; leave nil at the root.
    func appColorScheme(presenterScheme: ColorScheme? = nil, isDarkroom: Bool = false) -> some View {
        modifier(AppColorScheme(presenterScheme: presenterScheme, isDarkroom: isDarkroom))
    }
}
