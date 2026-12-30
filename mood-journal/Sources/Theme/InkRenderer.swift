import SwiftUI

/// Draws text letter by letter: each one rises out of a soft blur, a little after the one before.
struct InkRenderer: TextRenderer, Animatable {
    /// 0 is unwritten, 1 is plain text.
    var progress: Double
    /// Leaving letters go up, arriving ones come from below.
    var leaves = false

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    /// The part of the whole time that one letter needs.
    private static let share = 0.45

    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        guard progress < 1 else {
            for line in layout { context.draw(line) }
            return
        }
        let slices = layout.flatMap { $0 }.flatMap { $0 }
        let last = Double(max(slices.count - 1, 1))
        for (index, slice) in slices.enumerated() {
            let start = Double(index) / last * (1 - Self.share)
            let linear = min(max((progress - start) / Self.share, 0), 1)
            let shown = linear * linear * (3 - 2 * linear)
            guard shown > 0 else { continue }
            var letter = context
            letter.opacity = shown
            let height = slice.typographicBounds.rect.height
            letter.translateBy(x: 0, y: (leaves ? -1 : 1) * (1 - shown) * height * 0.45)
            if shown < 1 { letter.addFilter(.blur(radius: (1 - shown) * height * 0.22)) }
            letter.draw(slice, options: .disablesSubpixelQuantization)
        }
    }
}
