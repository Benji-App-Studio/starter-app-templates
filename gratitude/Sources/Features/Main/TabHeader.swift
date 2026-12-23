import SwiftUI

extension View {
    /// The shared top bar of each tab: the avatar at the leading edge opens Profile & Settings.
    func tabHeader(_ title: String) -> some View {
        modifier(TabHeader(title: title))
    }
}

private struct TabHeader: ViewModifier {
    let title: String
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router

    func body(content: Content) -> some View {
        content
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    AvatarButton(name: model.name) { router.showsProfile = true }
                }
                .sharedBackgroundVisibility(.hidden)
            }
    }
}
