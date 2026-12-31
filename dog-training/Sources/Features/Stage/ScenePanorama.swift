import SwiftUI

/// One or more places side by side, as wide as they are, seen through a window. `place` is the spot in the
/// middle of the window: 0.5 is the middle of the first picture, 1.5 the middle of the second. Between two
/// places stands a door post. Moving `place` walks along them.
struct ScenePanorama: View, Animatable {
    let scenes: [SceneArt]
    var place: Double
    /// The picture's height for the window's height: more than 1 cuts off some of the sky.
    var zoom: CGFloat = 1

    nonisolated var animatableData: Double {
        get { place }
        set { place = newValue }
    }

    var body: some View {
        GeometryReader { proxy in
            let window = proxy.size
            let height = max(window.height * zoom, window.width / (scenes.first?.shape ?? 1))
            let widths = scenes.map { $0.shape * height }
            let total = widths.reduce(0, +)
            let whole = min(max(Int(place), 0), scenes.count - 1)
            let before = widths.prefix(whole).reduce(0, +)
            let middle = before + widths[whole] * (place - Double(whole))
            let left = min(max(middle - window.width / 2, 0), max(total - window.width, 0))
            HStack(spacing: 0) {
                ForEach(Array(scenes.enumerated()), id: \.offset) { index, scene in
                    Image(scene.assetName)
                        .resizable()
                        // The way back home: the same room from the other side.
                        .scaleEffect(x: index > 0 && scene == .home ? -1 : 1)
                        .frame(width: widths[index], height: height)
                        .overlay(alignment: .leading) {
                            if index > 0 { DoorPost().offset(x: -DoorPost.width / 2) }
                        }
                        .zIndex(Double(index))
                }
            }
            .frame(width: window.width, height: window.height, alignment: .bottomLeading)
            .offset(x: -left)
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// The frame of the door between the house and the park.
private struct DoorPost: View {
    static let width: CGFloat = 22

    var body: some View {
        Rectangle()
            .fill(Theme.doorPost)
            .overlay(alignment: .leading) { Rectangle().fill(.white.opacity(0.28)).frame(width: 3).padding(.leading, 5) }
            .overlay(alignment: .trailing) { Rectangle().fill(.black.opacity(0.14)).frame(width: 4) }
            .frame(width: Self.width)
            .shadow(color: .black.opacity(0.18), radius: 6)
    }
}
