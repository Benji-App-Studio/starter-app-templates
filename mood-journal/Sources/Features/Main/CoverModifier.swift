import SwiftUI

/// Tells the app that a page covers the tabs, from its arrival until it has gone.
struct CoverModifier: ViewModifier {
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        content
            .onAppear { model.openCovers += 1 }
            .onDisappear { model.openCovers -= 1 }
    }
}

extension View {
    /// Put on the content of a cover that can end a day's first activity: the streak page waits for it.
    func holdsStreak() -> some View { modifier(CoverModifier()) }
}
