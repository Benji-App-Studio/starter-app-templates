import SwiftUI

/// A − or + key beside the amount field: a full 56 pt square with a text label for VoiceOver.
struct StepperKey: View {
    let title: String
    let systemImage: String
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.primaryButton, height: Theme.Size.primaryButton)
                .background(Theme.sunken, in: .rect(cornerRadius: Theme.Radius.control))
                .opacity(isEnabled ? 1 : Theme.Fade.disabled)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
    }
}
