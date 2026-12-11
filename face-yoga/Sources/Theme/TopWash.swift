import SwiftUI

/// The soft accent wash behind the top of the Exercise and Today tabs. The first stretch is solid
/// so it meets the status bar scrim without a seam, then it fades into the page.
struct TopWash: ViewModifier {
    private static let height: CGFloat = 380

    func body(content: Content) -> some View {
        content
            .background(alignment: .top) {
                LinearGradient(stops: [
                    .init(color: Theme.accentSoft, location: 0),
                    .init(color: Theme.accentSoft, location: 0.2),
                    .init(color: Theme.background, location: 1),
                ], startPoint: .top, endPoint: .bottom)
                .frame(height: Self.height)
            }
            .background(Theme.background)
            .statusBarScrim(Theme.accentSoft)
    }
}

extension View {
    func topWash() -> some View {
        modifier(TopWash())
    }
}
