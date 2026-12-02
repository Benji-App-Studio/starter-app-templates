import SwiftUI

/// A square plus or minus button with a thin ink border.
struct StepButton: View {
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
                    RoundedRectangle(cornerRadius: Theme.Radius.control)
                        .strokeBorder(Theme.ink, lineWidth: Theme.Rule.hair)
                }
                .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
        }
        .disabled(!isEnabled)
        .buttonStyle(PressStyle())
    }
}
