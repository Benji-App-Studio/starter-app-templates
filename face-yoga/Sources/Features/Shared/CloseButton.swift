import SwiftUI

/// The X on the paywall screens and sheets. 44 pt.
struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .accessibilityLabel("Close")
    }
}
