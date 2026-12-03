import SwiftUI

/// The textured paper every screen sits on, tiled so it never stretches.
struct PaperBackground: View {
    var body: some View {
        Image(decorative: "Paper")
            .resizable(resizingMode: .tile)
            .background(Theme.paper)
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

extension View {
    func paperBackground() -> some View {
        background { PaperBackground() }
    }
}
