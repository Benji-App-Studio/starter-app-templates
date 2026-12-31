import SwiftUI

/// A camera screen in miniature: the loaded camera, the viewfinder, the shutter and the camera body.
struct ViewfinderCard: View {
    static let pictures = [
        SamplePicture(name: "scene-bike", recipe: EditRecipe(presetID: "pocketflash"), maxPixel: 800),
        SamplePicture(name: "scene-window", recipe: EditRecipe(presetID: "honey200"), maxPixel: 200),
    ]

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.Darkroom.accent)
                Spacer()
                Text("Pocket")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.Darkroom.ink)
                Spacer()
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.Darkroom.ink)
            }
            .frame(height: 22)
            ScenePhoto(Self.pictures[0])
                .frame(width: 268, height: 286)
                .clipShape(.rect(cornerRadius: Theme.Radius.print))
            HStack {
                ScenePhoto(Self.pictures[1])
                    .frame(width: 44, height: 44)
                    .clipShape(.rect(cornerRadius: 6))
                Spacer()
                ZStack {
                    Circle().strokeBorder(Theme.Darkroom.paper, lineWidth: 3)
                    Circle().fill(Theme.Darkroom.paper).padding(7)
                }
                .frame(width: 64, height: 64)
                Spacer()
                Image(decorative: "camera-pocket")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 52, height: 44)
            }
        }
        .padding(16)
        .frame(width: 300)
        .background {
            RoundedRectangle(cornerRadius: 28)
                .fill(Theme.Darkroom.panel)
                .shadow(color: .black.opacity(0.4), radius: 20, y: 10)
        }
        .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(.white.opacity(0.08)))
        .accessibilityHidden(true)
    }
}
