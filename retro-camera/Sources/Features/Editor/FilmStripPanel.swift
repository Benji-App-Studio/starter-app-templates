import SwiftUI

/// The films on shelves: a row of shelf names, then this photo in every film as tall thumbs with a
/// thin rule between shelves. Tap a thumb to use it; tap it again to set its strength.
struct FilmStripPanel: View {
    @Binding var recipe: EditRecipe
    let thumbs: [String: RenderedImage]
    let entitled: Bool
    let onStrength: () -> Void

    @State private var shelf: FilmShelf?

    private var currentShelf: FilmShelf? { FilmShelf.shelf(of: recipe.presetID) }

    var body: some View {
        ScrollViewReader { proxy in
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.lg) {
                        ForEach(FilmShelf.allCases) { item in
                            Button {
                                shelf = item
                                withAnimation(Motion.step) { proxy.scrollTo(item.filmIDs[0], anchor: .leading) }
                            } label: {
                                Text(item.title)
                                    .font(Theme.Typeface.callout.weight(.semibold))
                                    .foregroundStyle(item == (shelf ?? currentShelf) ? Theme.Darkroom.ink : Theme.Darkroom.secondary.opacity(0.7))
                                    .frame(minHeight: Theme.Size.tap)
                                    .contentShape(.rect)
                            }
                            .accessibilityAddTraits(item == (shelf ?? currentShelf) ? .isSelected : [])
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                }
                .scrollIndicators(.hidden)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)

                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(FilmShelf.allCases) { item in
                            if item != FilmShelf.allCases.first {
                                Capsule()
                                    .fill(Theme.Darkroom.secondary.opacity(0.5))
                                    .frame(width: 1.5, height: 36)
                                    .padding(.horizontal, Theme.Spacing.xs)
                            }
                            ForEach(item.films) { preset in
                                FilmThumb(
                                    preset: preset,
                                    image: thumbs[preset.id],
                                    isSelected: recipe.presetID == preset.id,
                                    isLocked: preset.isPro && !entitled
                                ) {
                                    if recipe.presetID == preset.id {
                                        onStrength()
                                    } else {
                                        recipe.presetID = preset.id
                                        recipe.intensity = 1
                                        shelf = nil
                                    }
                                }
                                .id(preset.id)
                            }
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, 2)
                }
                .scrollIndicators(.hidden)
            }
            .onAppear { proxy.scrollTo(recipe.presetID, anchor: .center) }
        }
        .padding(.top, Theme.Spacing.xs)
    }
}

/// This photo in one film: a tall thumb, a white edge when chosen, and the strength mark when
/// tapping again opens the ruler.
struct FilmThumb: View {
    let preset: FilmPreset
    let image: RenderedImage?
    let isSelected: Bool
    let isLocked: Bool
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
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(isSelected ? Theme.Darkroom.paper : .clear, lineWidth: 2)
            )
            .overlay(alignment: .topTrailing) {
                if isLocked { ProBadge().scaleEffect(0.8).padding(2) }
            }
            .animation(Motion.quick, value: isSelected)
            .animation(Motion.step, value: image == nil)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(preset.name)
        .accessibilityValue(isLocked ? "Pro" : "")
        .accessibilityHint(isSelected ? "Tap to set the strength" : "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
