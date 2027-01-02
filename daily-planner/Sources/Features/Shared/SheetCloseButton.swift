import SwiftUI

/// The round grey X in the top corner of a sheet or card.
struct SheetCloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.footnote.weight(.bold))
                .foregroundStyle(Theme.secondary)
                .frame(width: 30, height: 30)
                .background(Theme.sunk, in: .circle)
                .frame(width: Theme.Size.target, height: Theme.Size.target)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityLabel("Close")
    }
}
