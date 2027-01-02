import SwiftUI

/// The table and its checked cloth, in the blue of Pip's scarf. It runs towards us, so the checks grow.
struct Cloth: View {
    let layout: TableLayout

    var body: some View {
        Canvas { context, size in
            let blue = Color(hex: 0x6FA6CF)
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: 0xF9FBFE)))
            // Lines that run away meet far behind the wall.
            let far = CGPoint(x: size.width / 2, y: -460)
            let depth = max(size.height, 320)
            let step: CGFloat = 74
            for index in -9...9 {
                let x = size.width / 2 + CGFloat(index) * step * 2 - step / 2
                func edge(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: far.x + (x - far.x) * (y - far.y) / (depth - far.y), y: y) }
                var path = Path()
                path.move(to: edge(x, 0))
                path.addLine(to: edge(x + step, 0))
                path.addLine(to: edge(x + step, depth))
                path.addLine(to: edge(x, depth))
                path.closeSubpath()
                context.fill(path, with: .color(blue.opacity(0.42)))
            }
            var y: CGFloat = 9
            var height: CGFloat = 15
            while y < depth {
                context.fill(Path(CGRect(x: 0, y: y, width: size.width, height: height)), with: .color(blue.opacity(0.42)))
                y += height * 2.06
                height *= 1.17
            }
            // The far edge catches the light, and the cloth gets a little darker towards us.
            context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: 2.5)), with: .color(.white))
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(
                Gradient(colors: [Color(hex: 0x2F4F78).opacity(0), Color(hex: 0x2F4F78).opacity(0.16)]),
                startPoint: .zero, endPoint: CGPoint(x: 0, y: depth)))
        }
        .frame(width: layout.size.width, height: layout.size.height)
    }
}
