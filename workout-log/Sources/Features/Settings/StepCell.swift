import SwiftUI

/// A − or + cell beside a Settings value: a full 44 pt square on the steel step.
struct StepCell: View {
    let systemImage: String
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(Theme.Icon.bar)
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
                .opacity(isEnabled ? 1 : Theme.Opacity.disabled)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(!isEnabled)
    }
}
