import SwiftUI

/// A sheet with its ink. `days` is how many days are on it (parts of a day count), and `pass` is the
/// share that is being rolled on right now.
struct PrintView: View {
    let sheet: PrintSheet
    /// 0 to `PrintSheet.length`.
    var days: Double
    var pass: InkPass?
    /// Where Dot is while it rolls over, 0 at the left edge and 1 at the right.
    var roller: Double?

    var body: some View {
        let table = PrintShop.table(for: sheet)
        let inks = (ground: sheet.ground.ink, picture: sheet.ink.ink)
        Canvas { context, size in
            let side = size.width
            let printed = Float(days / Double(PrintSheet.length))
            context.fill(ghosts(table.picture, side: side, after: printed), with: .color(Theme.ghost))
            context.fill(dots(table.ground, side: side, upTo: printed), with: .color(inks.ground))
            context.fill(dots(table.picture, side: side, upTo: printed), with: .color(inks.picture))
            context.fill(dots(table.line, side: side, upTo: printed), with: .color(Theme.line))
            if let roller {
                context.translateBy(x: roller * side, y: side / 2)
                // One turn for each way round: a ball this size rolls its own girth.
                context.rotate(by: .radians(roller * 2))
                context.translateBy(x: -side / 2, y: -side / 2)
                DotDrawing(mood: .cheer).rolled(in: &context, size: size)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private func dots(_ dots: [InkDot], side: CGFloat, upTo printed: Float) -> Path {
        Path { path in
            for dot in dots {
                var wide: CGFloat = 1
                if dot.order >= printed {
                    guard let pass, let wet = pass.stretch(at: dot) else { continue }
                    wide = wet
                }
                let radius = CGFloat(dot.radius) * side
                path.addEllipse(in: CGRect(
                    x: CGFloat(dot.x) * side - radius * wide, y: CGFloat(dot.y) * side - radius / wide,
                    width: radius * 2 * wide, height: radius * 2 / wide
                ))
            }
        }
    }

    /// The pencil marks of the picture that is still to come.
    private func ghosts(_ dots: [InkDot], side: CGFloat, after printed: Float) -> Path {
        let radius = side * 0.0042
        return Path { path in
            for dot in dots where dot.order >= printed {
                path.addEllipse(in: CGRect(x: CGFloat(dot.x) * side - radius, y: CGFloat(dot.y) * side - radius, width: radius * 2, height: radius * 2))
            }
        }
    }
}
