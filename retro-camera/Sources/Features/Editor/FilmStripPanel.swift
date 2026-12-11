import SwiftUI

/// The films as a strip of small prints of this photo, plus an intensity slider for the chosen one.
struct FilmStripPanel: View {
    @Binding var recipe: EditRecipe
    let thumbs: [String: RenderedImage]
    let entitled: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ScrollViewReader { proxy in
                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(FilmCatalog.withOriginal) { preset in
                            FilmThumb(
                                preset: preset,
                                image: thumbs[preset.id],
                                isSelected: recipe.presetID == preset.id,
                                isLocked: preset.isPro && !entitled
                            ) {
                                recipe.presetID = preset.id
                                recipe.intensity = 1
                            }
                            .id(preset.id)
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                }
                .scrollIndicators(.hidden)
                .onAppear { proxy.scrollTo(recipe.presetID, anchor: .center) }
            }
            if recipe.presetID != FilmCatalog.original.id {
                DarkroomSlider(title: "Strength", value: $recipe.intensity, range: 0...1)
                    .padding(.horizontal, Theme.Spacing.md)
            } else {
                Text(FilmCatalog.original.note)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.Darkroom.secondary)
                    .frame(height: Theme.Size.tap)
            }
        }
        .padding(.top, Theme.Spacing.sm)
    }
}

struct FilmThumb: View {
    let preset: FilmPreset
    let image: RenderedImage?
    let isSelected: Bool
    let isLocked: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: Theme.Spacing.xxs) {
                ZStack {
                    Theme.Darkroom.control
                    if let image {
                        Image(decorative: image.cgImage, scale: 1)
                            .resizable()
                            .scaledToFill()
                            .transition(.opacity)
                    }
                }
                .frame(width: Theme.Size.filmThumb, height: Theme.Size.filmThumb)
                .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.chip)
                        .stroke(isSelected ? Theme.Darkroom.accent : .clear, lineWidth: 2)
                )
                .overlay(alignment: .topTrailing) {
                    if isLocked { ProBadge().padding(Theme.Spacing.xxs) }
                }
                Text(preset.name)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(isSelected ? Theme.Darkroom.ink : Theme.Darkroom.secondary)
                    .lineLimit(1)
                    .frame(width: Theme.Size.filmThumb + 8)
            }
            .animation(Motion.quick, value: isSelected)
            .animation(Motion.step, value: image == nil)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(preset.name)
        .accessibilityValue(isLocked ? "Pro" : "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
