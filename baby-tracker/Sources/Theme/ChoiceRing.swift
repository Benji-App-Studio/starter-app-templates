import SwiftUI

/// The mark of a choice: a line drawn once round the shape, starting at the top.
struct ChoiceRing<S: InsettableShape>: View {
    let shape: S
    let isOn: Bool
    var color = Theme.accent

    var body: some View {
        ZStack {
            shape.strokeBorder(Theme.outline, lineWidth: 1)
            shape.inset(by: 1.25)
                .trim(from: 0, to: isOn ? 1 : 0)
                .stroke(color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .rotationEffect(shape is Circle ? .degrees(-90) : .zero)
        }
        .animation(isOn ? Motion.draw : Motion.quick, value: isOn)
    }
}
