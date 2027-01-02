import SwiftUI

/// The pattern woven into a cloth. Each color has its own, so a cloth is known without its color.
enum Weave {
    case stripes, check, dots, pinstripe, bands, twill, crosses

    /// Draws the pattern, thin enough that words on the cloth stay easy to read.
    func draw(in context: inout GraphicsContext, size: CGSize, color: Color) {
        let faint = GraphicsContext.Shading.color(color.opacity(0.16))
        switch self {
        case .stripes:
            for y in stride(from: 6, through: size.height, by: 18) {
                context.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 7)), with: faint)
            }
        case .check:
            for y in stride(from: 0, through: size.height, by: 22) {
                context.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 11)), with: faint)
            }
            for x in stride(from: 0, through: size.width, by: 22) {
                context.fill(Path(CGRect(x: x, y: 0, width: 11, height: size.height)), with: faint)
            }
        case .dots:
            var odd = false
            for y in stride(from: 8, through: size.height, by: 13) {
                for x in stride(from: odd ? 14 : 5, through: size.width, by: 18) {
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 5, height: 5)),
                                 with: .color(color.opacity(0.24)))
                }
                odd.toggle()
            }
        case .pinstripe:
            for x in stride(from: 5, through: size.width, by: 11) {
                context.fill(Path(CGRect(x: x, y: 0, width: 2.5, height: size.height)), with: faint)
            }
        case .bands:
            for x in [0.06, 0.11, 0.87, 0.92] {
                context.fill(Path(CGRect(x: size.width * x, y: 0, width: 6, height: size.height)), with: faint)
            }
        case .twill:
            var path = Path()
            for x in stride(from: -size.height, through: size.width, by: 14) {
                path.move(to: CGPoint(x: x, y: size.height))
                path.addLine(to: CGPoint(x: x + size.height, y: 0))
            }
            context.stroke(path, with: faint, lineWidth: 4)
        case .crosses:
            var path = Path()
            var odd = false
            for y in stride(from: 10, through: size.height, by: 15) {
                for x in stride(from: odd ? 17 : 7, through: size.width, by: 22) {
                    path.move(to: CGPoint(x: x - 3, y: y))
                    path.addLine(to: CGPoint(x: x + 3, y: y))
                    path.move(to: CGPoint(x: x, y: y - 3))
                    path.addLine(to: CGPoint(x: x, y: y + 3))
                }
                odd.toggle()
            }
            context.stroke(path, with: .color(color.opacity(0.28)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
    }
}
