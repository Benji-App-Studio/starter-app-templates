import SwiftUI

extension EnvironmentValues {
    /// True for the copy of the words that is drawn under water.
    @Entry var isUnderWater = false
}

/// Draws its content twice, in ink above the surface and in white below it, cut exactly along the waves. Words that
/// the water closes over stay easy to read. The content must fill the screen, as the water does.
struct Submerged<Content: View>: View {
    let water: WaterBody
    @ViewBuilder let content: Content
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let _ = water.revision
        ZStack {
            content.mask { edge(isUnder: false) }
            content
                .environment(\.isUnderWater, true)
                .mask { edge(isUnder: true) }
                .accessibilityHidden(true)
                .allowsHitTesting(false)
        }
    }

    private func edge(isUnder: Bool) -> some View {
        TimelineView(.animation(paused: !water.isMoving || water.isHidden)) { time in
            Canvas { context, size in
                _ = time.date
                var path = WaterPainter(water: water, colors: WaterColors(scheme), size: size).body(offset: 6)
                if !isUnder {
                    path = Path(CGRect(x: 0, y: -80, width: size.width, height: size.height + 200)).subtracting(path)
                }
                context.fill(path, with: .color(.black))
            }
            .ignoresSafeArea()
        }
    }
}
