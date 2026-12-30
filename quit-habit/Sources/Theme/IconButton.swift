import SwiftUI

/// An icon-only button with a full 44 pt hit area and a text label for VoiceOver: Back and Close.
struct IconButton: View {
    let title: String
    let systemImage: String
    var tint = Theme.secondary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .buttonStyle(PressStyle())
    }
}
