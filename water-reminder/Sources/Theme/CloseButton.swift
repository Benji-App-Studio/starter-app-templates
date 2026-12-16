import SwiftUI

/// The round X in the top corner of sheets and the paywall.
struct CloseButton: View {
    var label = "Close"
    var fill: Color = Theme.closeFill
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .heavy))
                .foregroundStyle(.white)
                .frame(width: Theme.Size.closeButton, height: Theme.Size.closeButton)
                .background(fill, in: .circle)
                .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
