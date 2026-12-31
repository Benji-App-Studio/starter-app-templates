import SwiftUI

extension View {
    /// The bar over a `SceneSheet`: clear, with only Back and the heart. The title stays for VoiceOver and
    /// the back menu.
    func scenePageBar(title: String, favoriteID: String) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(removing: .title)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { FavoriteButton(id: favoriteID) }
            }
            .clearBarOverScene()
    }

    /// Leaves the picture under the status bar sharp until the page's words come up to it.
    func clearBarOverScene() -> some View {
        modifier(ClearBarOverScene())
    }
}

private struct ClearBarOverScene: ViewModifier {
    @State private var showsScene = true

    func body(content: Content) -> some View {
        content
            .scrollEdgeEffectHidden(showsScene, for: .top)
            .onScrollGeometryChange(for: Bool.self) { scroll in
                scroll.contentOffset.y + scroll.contentInsets.top < Theme.Size.sceneSmall / 2
            } action: { _, isOverScene in
                showsScene = isOverScene
            }
    }
}
