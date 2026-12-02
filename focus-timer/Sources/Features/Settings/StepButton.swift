import SwiftUI

/// The minus or plus beside a plan value: a round key with a full 44 pt target on the label itself,
/// so the whole circle takes the tap. Dims and stops at the end of its range.
struct StepButton: View {
    let title: String
    let systemImage: String
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .background(Theme.background, in: .circle)
                .overlay {
                    Circle().strokeBorder(Theme.hairline, lineWidth: Theme.Stroke.hairline)
                }
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
        .disabled(!isEnabled)
    }
}
