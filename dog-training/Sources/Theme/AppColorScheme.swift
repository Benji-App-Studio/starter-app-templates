import SwiftUI

/// The theme picked in Settings, for a cover that stays open while it changes. A cover keeps its last
/// look when it is told "no preference", so System passes on what the page under it shows.
struct AppColorScheme: ViewModifier {
    @Environment(AppModel.self) private var model
    let presenterScheme: ColorScheme

    func body(content: Content) -> some View {
        content.preferredColorScheme(model.appearance.colorScheme ?? presenterScheme)
    }
}

extension View {
    /// Pass the presenting view's `colorScheme`.
    func appColorScheme(presenterScheme: ColorScheme) -> some View {
        modifier(AppColorScheme(presenterScheme: presenterScheme))
    }
}
