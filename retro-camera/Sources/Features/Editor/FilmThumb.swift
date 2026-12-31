import SwiftUI

/// This photo in one film: a tall thumb, a white edge when chosen, and the strength mark when
/// tapping again opens the ruler.
struct FilmThumb: View {
    let preset: FilmPreset
    let image: RenderedImage?
    let isSelected: Bool
    let isLocked: Bool
    let ring: Namespace.ID
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Theme.Darkroom.control
                if let image {
                    Image(decorative: image.cgImage, scale: 1)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                }
                if isSelected {
                    Color.black.opacity(0.35)
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.Darkroom.paper)
                }
            }
            .frame(width: 50, height: 64)
            .clipShape(.rect(cornerRadius: 6))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(Theme.Darkroom.paper, lineWidth: 2)
                        .matchedGeometryEffect(id: "ring", in: ring)
                }
            }
            .overlay(alignment: .topTrailing) {
                if isLocked { ProBadge().scaleEffect(0.8).padding(2) }
            }
            .animation(Motion.appear, value: image == nil)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(preset.name)
        .accessibilityValue(isLocked ? "Pro" : "")
        .accessibilityHint(isSelected ? "Tap to set the strength" : "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
