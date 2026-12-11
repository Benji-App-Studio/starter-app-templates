import SwiftUI

/// The day's progress photo in a dashed ring, or an invitation to take one.
struct PhotoRing: View {
    let file: String?
    let action: () -> Void

    @State private var image: UIImage?

    var body: some View {
        Button(action: action) {
            ZStack {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                } else {
                    Theme.surface
                    VStack(spacing: Theme.Spacing.xs) {
                        Image(systemName: "camera.fill").font(.title)
                        Text("Add your photo").font(Theme.Typeface.caption.weight(.medium))
                    }
                    .foregroundStyle(Theme.accent)
                }
            }
            .frame(width: Theme.Size.photoRing - Theme.Spacing.md, height: Theme.Size.photoRing - Theme.Spacing.md)
            .clipShape(.circle)
            .padding(Theme.Spacing.xs)
            .overlay {
                Circle().strokeBorder(Theme.accent, style: StrokeStyle(lineWidth: 2, dash: image == nil ? [6, 6] : []))
            }
            .contentShape(.circle)
            .animation(Motion.screen, value: image == nil)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(image == nil ? "Add a progress photo" : "Progress photo")
        .accessibilityHint(image == nil ? "Opens the camera" : "Retake or remove")
        .task(id: file) {
            image = file.flatMap(SelfieStore.image)
        }
    }
}
