import SwiftUI

/// A close-up of one muscle group on a small rounded tile: the muscle rows and the muscle question.
struct MuscleTile: View {
    let muscle: MuscleGroup
    var tint: Color = Theme.accent
    var size: CGFloat = Theme.Size.muscleTile

    @Environment(AppModel.self) private var model

    var body: some View {
        let sex = model.profile.sex
        BodyFigureView(figure: muscle == .back ? .back(sex) : .front(sex), focus: muscle, light: 1) { part in
            part == muscle ? tint : Theme.bodyBase
        }
        .frame(width: size, height: size)
        .background(Theme.raised)
        .clipShape(.rect(cornerRadius: Theme.Radius.button))
        .accessibilityHidden(true)
    }
}
