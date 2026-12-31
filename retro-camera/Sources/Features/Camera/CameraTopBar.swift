import SwiftUI

/// Flash, the loaded film with the camera's line, and the front and back switch.
struct CameraTopBar: View {
    let camera: CameraBody
    let isLive: Bool
    let flashOn: Bool
    let onFlash: () -> Void
    let onSwitch: () -> Void

    var body: some View {
        HStack {
            GlyphButton(title: flashOn ? "Flash on" : "Flash off", symbol: flashOn ? "bolt.fill" : "bolt.slash",
                        font: .title3, tint: flashOn ? Theme.Darkroom.accent : Theme.Darkroom.ink, action: onFlash)
            .disabled(!isLive)
            .opacity(isLive ? 1 : 0.4)

            VStack(spacing: 2) {
                Text(camera.recipe.preset.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.Darkroom.ink)
                Text(camera.line)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.Darkroom.secondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .id(camera)
            .transition(Uncovered())
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)

            GlyphButton(title: "Switch camera", symbol: "arrow.triangle.2.circlepath", font: .title3, action: onSwitch)
                .disabled(!isLive)
                .opacity(isLive ? 1 : 0.4)
        }
        .animation(Motion.quick, value: camera)
        .padding(.horizontal, Theme.Spacing.discGutter)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
