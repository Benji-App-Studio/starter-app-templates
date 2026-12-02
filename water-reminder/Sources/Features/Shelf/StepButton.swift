import SwiftUI

/// The round minus and plus beside the amount field.
struct StepButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(title, systemImage: systemImage, action: action)
            .labelStyle(.iconOnly)
            .font(Theme.Typeface.headline)
            .foregroundStyle(Theme.ink)
            .frame(width: Theme.Size.stepper, height: Theme.Size.stepper)
            .background(Theme.background, in: .circle)
            .contentShape(.circle)
            .buttonStyle(PressStyle())
    }
}
