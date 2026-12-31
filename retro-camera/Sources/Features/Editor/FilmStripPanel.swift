import SwiftUI

/// The films on shelves: a row of shelf names, then this photo in every film as tall thumbs with a
/// thin rule between shelves. Tap a thumb to use it; tap it again to set its strength.
struct FilmStripPanel: View {
    @Binding var recipe: EditRecipe
    let thumbs: [String: RenderedImage]
    let entitled: Bool
    let onStrength: () -> Void

    @State private var shelf: FilmShelf?
    @Namespace private var ring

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
                                    .foregroundStyle(item == (shelf ?? currentShelf) ? Theme.Darkroom.ink : Theme.Darkroom.secondary)
                                    .frame(minHeight: Theme.Size.tap)
                                    .contentShape(.rect)
                            }
                            .accessibilityAddTraits(item == (shelf ?? currentShelf) ? .isSelected : [])
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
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
                                    isLocked: preset.isPro && !entitled,
                                    ring: ring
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
                    .animation(Motion.quick, value: recipe.presetID)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, 2)
                }
                .scrollIndicators(.hidden)
            }
            .onAppear { proxy.scrollTo(recipe.presetID, anchor: .center) }
        }
        .padding(.top, Theme.Spacing.xs)
    }
}
