import SwiftUI

/// Draws art designed at a fixed size, scaled down to fit the space it is given (never up), so
/// a composed picture keeps its proportions when the text below it grows.
struct FittedArt<Content: View>: View {
    let size: CGSize
    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { proxy in
            let scale = min(1, proxy.size.width / size.width, proxy.size.height / size.height)
            content
                .frame(width: size.width, height: size.height)
                .scaleEffect(max(scale, 0.01))
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}
