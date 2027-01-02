import SwiftUI

/// A small folded piece of one of the six papers.
struct PaperSwatch: View {
    let paper: BellowsPaper
    var folds = 4

    var body: some View {
        Canvas { context, size in
            let width = size.width / CGFloat(folds), dip = size.height * 0.08
            for fold in 0..<folds {
                let left = CGFloat(fold) * width, isUp = fold.isMultiple(of: 2)
                let panel = Path { path in
                    path.addLines([CGPoint(x: left, y: isUp ? dip : 0), CGPoint(x: left + width, y: isUp ? 0 : dip),
                                   CGPoint(x: left + width, y: size.height - (isUp ? 0 : dip)),
                                   CGPoint(x: left, y: size.height - (isUp ? dip : 0))])
                    path.closeSubpath()
                }
                context.fill(panel, with: .color(paper.ground))
                var print = context
                print.translateBy(x: left, y: dip)
                print.scaleBy(x: width, y: size.height - dip * 2)
                print.fill(paper.motif(fold), with: .color(paper.print))
                context.fill(panel, with: .color(isUp ? .white.opacity(0.08) : .black.opacity(0.16)))
            }
        }
        .clipShape(.rect(cornerRadius: 5))
        .accessibilityHidden(true)
    }
}
