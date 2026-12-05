import SwiftUI

/// The X on paywall screens and sheets. 44 pt.
struct CloseButton: View {
    var ink: ThemeColor = Theme.muted
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.body.weight(.semibold))
                .foregroundStyle(ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Close")
    }
}
