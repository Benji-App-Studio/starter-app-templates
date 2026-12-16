import SwiftUI

/// Applies the theme chosen in Settings. Presented covers keep the scheme they opened with, so
/// each one applies it too; otherwise switching the theme inside Settings would not repaint it.
struct AppColorScheme: ViewModifier {
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        content.preferredColorScheme(model.appearance.colorScheme)
    }
}

extension View {
    func appColorScheme() -> some View {
        modifier(AppColorScheme())
    }
}
