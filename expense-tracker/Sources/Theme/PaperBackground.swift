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
    /// Paper under a button that stays at the bottom: what scrolls goes soft before it reaches it.
    func ground() -> some View {
        background {
            LinearGradient(stops: [.init(color: Theme.paper.opacity(0), location: 0), .init(color: Theme.paper, location: 0.14)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        }
    }

    /// The same above a page that scrolls, for the controls that stay at the top.
    func headGround() -> some View {
        background {
            LinearGradient(stops: [.init(color: Theme.paper, location: 0.86), .init(color: Theme.paper.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        }
    }

    /// Paper behind the clock, so nothing that scrolls is ever written over it.
    func clockGround() -> some View {
        overlay {
            GeometryReader { proxy in
                let inset = proxy.safeAreaInsets.top
                LinearGradient(stops: [.init(color: Theme.paper, location: 0.8), .init(color: Theme.paper.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom)
                    .frame(height: inset + 8)
                    .offset(y: -inset)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    func paperBackground() -> some View {
        background { PaperBackground() }
    }
}
