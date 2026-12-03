import SwiftUI

/// A straight line through the middle of its frame, horizontal or vertical, stroked dashed.
nonisolated struct DashedLine: Shape {
    var axis: Axis = .horizontal

    func path(in rect: CGRect) -> Path {
        var path = Path()
        if axis == .horizontal {
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        } else {
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        }
        return path
    }
}

/// A dashed hairline rule between rows.
struct DashedRule: View {
    var axis: Axis = .horizontal

    var body: some View {
        DashedLine(axis: axis)
            .stroke(Theme.rule, style: Theme.Stroke.dash)
            .frame(width: axis == .vertical ? 1 : nil, height: axis == .horizontal ? 1 : nil)
            .accessibilityHidden(true)
    }
}
