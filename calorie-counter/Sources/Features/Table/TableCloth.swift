import SwiftUI

/// The checked cloth on Berry's table. Its lower edge is cut in waves, like a bite row by row.
struct TableCloth: View {
    var scalloped = true

    var body: some View {
        Canvas { context, size in
            var cloth = context
            cloth.clip(to: scalloped ? Self.edge(in: size) : Path(CGRect(origin: .zero, size: size)))
            cloth.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Theme.cloth))
            let check: CGFloat = 22
            var x: CGFloat = (size.width / 2).truncatingRemainder(dividingBy: check * 2) - check * 2.5
            while x < size.width {
                cloth.fill(Path(CGRect(x: x, y: 0, width: check, height: size.height)), with: .color(Theme.clothStripe))
                x += check * 2
            }
            // Counted from the lower edge, so the pattern does not run when the cloth gets longer.
            var y = size.height - check * 1.5
            while y > -check {
                cloth.fill(Path(CGRect(x: 0, y: y, width: size.width, height: check)), with: .color(Theme.clothStripe))
                y -= check * 2
            }
        }
        .accessibilityHidden(true)
    }

    private static let bump: CGFloat = 9

    private static func edge(in size: CGSize) -> Path {
        let count = max(1, (size.width / 26).rounded())
        let width = size.width / count
        return Path { path in
            path.move(to: .zero)
            path.addLine(to: CGPoint(x: size.width, y: 0))
            path.addLine(to: CGPoint(x: size.width, y: size.height - bump))
            for index in stride(from: count, to: 0, by: -1) {
                path.addQuadCurve(to: CGPoint(x: width * (index - 1), y: size.height - bump),
                                  control: CGPoint(x: width * (index - 0.5), y: size.height + bump))
            }
            path.closeSubpath()
        }
    }
}
