import SwiftUI

/// Mira's face with a soft mark on each picked area.
struct FaceMap: View {
    let selection: Set<FaceArea>

    var body: some View {
        ArtImage(name: Art.miraFront)
            .frame(maxWidth: Theme.Size.areaFace)
            .overlay {
                GeometryReader { proxy in
                    ForEach(FaceArea.allCases) { area in
                        ForEach(points(for: area), id: \.x) { point in
                            Circle()
                                .fill(Theme.accent.opacity(0.35))
                                .overlay { Circle().strokeBorder(Theme.accent, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])) }
                                .frame(width: proxy.size.width * 0.1, height: proxy.size.width * 0.1)
                                .position(x: proxy.size.width * point.x, y: proxy.size.height * point.y)
                                .scaleEffect(selection.contains(area) ? 1 : 0.4)
                                .opacity(selection.contains(area) ? 1 : 0)
                        }
                    }
                }
                .animation(Motion.quick, value: selection)
                .allowsHitTesting(false)
            }
            .accessibilityHidden(true)
    }

    /// Eyes and cheeks are marked on both sides.
    private func points(for area: FaceArea) -> [UnitPoint] {
        area.zone.x == 0.5 ? [area.zone] : [area.zone, UnitPoint(x: 1 - area.zone.x, y: area.zone.y)]
    }
}
