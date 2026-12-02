import SwiftUI

/// A square − or + for the daily target: an outlined 44 pt box, like a cell of the label.
struct StepSquare: View {
    let title: String
    let systemImage: String
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.headline.weight(.heavy))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .overlay {
                    Rectangle()
                        .strokeBorder(Theme.ink, lineWidth: Theme.Rule.box)
                }
                .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
    }
}
