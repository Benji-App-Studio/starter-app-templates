import SwiftUI

/// The round camera shutter.
struct ShutterButton: View {
    let isBusy: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle().strokeBorder(Theme.onArt, lineWidth: 4)
                Circle().fill(Theme.onArt).padding(8)
                if isBusy { ProgressView().tint(Theme.inkOnArt) }
            }
            .frame(width: Theme.Size.shutter, height: Theme.Size.shutter)
            .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .disabled(isBusy)
        .accessibilityLabel("Take photo")
    }
}
