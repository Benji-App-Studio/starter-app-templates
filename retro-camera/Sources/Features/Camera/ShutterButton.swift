import SwiftUI

/// The shutter: a white disc in a ring. Shows a lock when the chosen body is Pro.
struct ShutterButton: View {
    let isLocked: Bool
    let isBusy: Bool
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .stroke(Theme.Darkroom.ink, lineWidth: 4)
                Circle()
                    .fill(Theme.Darkroom.ink)
                    .padding(8)
                if isBusy {
                    ProgressView().tint(Theme.Darkroom.background)
                } else if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.title3)
                        .foregroundStyle(Theme.Darkroom.background)
                }
            }
            .frame(width: Theme.Size.shutter, height: Theme.Size.shutter)
            .opacity(isEnabled ? 1 : 0.35)
        }
        .buttonStyle(ShutterPressStyle())
        .disabled(!isEnabled || isBusy)
        .accessibilityLabel(isLocked ? "Shutter, needs Pro" : "Shutter")
    }
}

private struct ShutterPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .animation(Motion.quick, value: configuration.isPressed)
    }
}
