import SwiftUI

/// The donut as a view. Every number of its look animates, so a bite, the icing and the sprinkles move.
struct DonutView: View, @MainActor Animatable {
    var look: DonutLook
    var detail = true

    var animatableData: AnimatablePair<AnimatablePair<Double, Double>, AnimatablePair<Double, Double>> {
        get { AnimatablePair(AnimatablePair(look.eaten, look.icing), AnimatablePair(look.sprinkles, look.baked)) }
        set {
            look.eaten = newValue.first.first
            look.icing = newValue.first.second
            look.sprinkles = newValue.second.first
            look.baked = newValue.second.second
        }
    }

    var body: some View {
        Canvas { context, size in
            DonutArt.draw(look, in: context, size: size, detail: detail)
        }
        .accessibilityHidden(true)
    }
}
