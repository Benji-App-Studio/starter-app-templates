import SwiftUI

/// A dog bone: a rounded shaft with two knobs at each end, drawn to fit its rect lying flat.
/// Used only for the faint backdrop pattern, so it never needs art files.
struct BoneShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        let knob = rect.height * 0.3
        let shaftHeight = rect.height * 0.42
        var path = Path()
        path.addRoundedRect(in: CGRect(x: rect.minX + knob, y: rect.midY - shaftHeight / 2,
                                       width: rect.width - knob * 2, height: shaftHeight),
                            cornerSize: CGSize(width: shaftHeight / 2, height: shaftHeight / 2))
        for x in [rect.minX + knob, rect.maxX - knob] {
            for y in [rect.midY - knob * 0.72, rect.midY + knob * 0.72] {
                path.addEllipse(in: CGRect(x: x - knob, y: y - knob, width: knob * 2, height: knob * 2))
            }
        }
        return path
    }
}
