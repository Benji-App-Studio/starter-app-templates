import SwiftUI

/// The round coral X that closes a card or the shop.
struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .black))
                .foregroundStyle(Theme.onColor)
                .frame(width: Theme.Size.close, height: Theme.Size.close)
                .background(Circle().fill(Theme.coral))
                .overlay(Circle().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
                .background(Circle().fill(Theme.ink).offset(y: Theme.Stroke.ink))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("Close")
    }
}
