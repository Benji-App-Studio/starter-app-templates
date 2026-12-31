import SwiftUI

/// The front and back figures side by side, each muscle group in the colour `fill` gives it. The body
/// follows the sex answer. The colour climbs up the body once when the map comes on screen; under Reduce
/// Motion it is there from the start.
struct BodyMap: View {
    var height: CGFloat = Theme.Size.bodyMap
    var showsFront = true
    var showsBack = true
    let fill: (MuscleGroup) -> Color

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isLit = false

    var body: some View {
        let sex = model.profile.sex
        HStack(spacing: Theme.Spacing.md) {
            if showsFront { figure(.front(sex)) }
            if showsBack { figure(.back(sex)) }
        }
        .onScrollVisibilityChange(threshold: 0.4) { isVisible in
            guard isVisible, !isLit else { return }
            withAnimation(Motion.pump) { isLit = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Body map")
    }

    private func figure(_ figure: BodyFigure) -> some View {
        BodyFigureView(figure: figure, light: isLit || reduceMotion ? 1 : 0, fill: fill)
            .aspectRatio(figure.size, contentMode: .fit)
            .frame(height: height)
    }
}
