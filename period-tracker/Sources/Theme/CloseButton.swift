import SwiftUI

/// The round grey X on the paywall, sheets and the article reader. 44 pt target.
struct CloseButton: View {
    var tint: Color = Theme.muted
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.footnote.weight(.bold))
                .foregroundStyle(tint)
                .frame(width: 30, height: 30)
                .background(Theme.well, in: .circle)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Close")
    }
}
