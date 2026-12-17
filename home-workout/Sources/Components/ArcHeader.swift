import SwiftUI

/// A flat accent field whose bottom edge bows down in a shallow curve. Sits behind the top of the
/// building, ready and finish screens, and Today.
nonisolated struct ArcShape: Shape {
    /// How far the middle of the bottom edge dips below its corners.
    var depth: CGFloat = 36

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - depth))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY - depth),
                          control: CGPoint(x: rect.midX, y: rect.maxY + depth))
        path.closeSubpath()
        return path
    }
}

/// A white disc with a symbol or a picture in it, ringed by the background so it reads as a badge
/// where it overlaps the arc.
struct Medallion: View {
    var symbol: String?
    var image: String?
    var size: CGFloat = 96

    var body: some View {
        ZStack {
            Circle().fill(Theme.surface)
            if let image {
                Image(decorative: image)
                    .resizable()
                    .scaledToFit()
                    .padding(size * 0.16)
            } else if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(Theme.accent)
            }
        }
        .frame(width: size, height: size)
        .padding(6)
        .background(Theme.background, in: .circle)
        .accessibilityHidden(true)
    }
}
