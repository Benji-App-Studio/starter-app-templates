import SwiftUI

/// The sill at a height that changes smoothly from page to page.
struct GrowingSill: View, Animatable {
    let width: CGFloat
    var height: CGFloat
    var top: CGFloat
    var pose: PosyPose?

    nonisolated var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { .init(height, top) }
        set { height = newValue.first; top = newValue.second }
    }

    var body: some View {
        SillScene(layout: SillLayout(size: CGSize(width: width, height: height), top: top), pose: pose)
    }
}
