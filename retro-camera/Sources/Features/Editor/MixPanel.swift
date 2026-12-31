import SwiftData
import SwiftUI

/// Saved looks as thumbs of this photo: yours first, then the lab's. One tap applies a mix.
struct MixPanel: View {
    @Binding var recipe: EditRecipe
    let thumbSource: SourceImage?
    let entitled: Bool
    let onSave: () -> Void

    @Query(sort: \Mix.createdAt, order: .reverse) private var mine: [Mix]

    var body: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Button(action: onSave) {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(systemName: entitled ? "plus" : "lock.fill")
                            .font(.title3)
                            .foregroundStyle(Theme.Darkroom.ink)
                            .frame(width: 64, height: 80)
                            .background(Theme.Darkroom.control, in: .rect(cornerRadius: 8))
                        Text("New mix")
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.Darkroom.secondary)
                    }
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(entitled ? "Save as a new mix" : "Save as a new mix, needs Pro")

                ForEach(mine) { mix in
                    thumb(name: mix.name, look: mix.recipe)
                }
                if !mine.isEmpty {
                    Capsule()
                        .fill(Theme.Darkroom.secondary.opacity(0.5))
                        .frame(width: 1.5, height: 44)
                        .padding(.top, 18)
                }
                ForEach(MixCatalog.all) { mix in
                    thumb(name: mix.name, look: mix.recipe)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private func thumb(name: String, look: EditRecipe) -> some View {
        let isOn = recipe == look
        return Button { recipe = look } label: {
            VStack(spacing: Theme.Spacing.xxs) {
                RenderedPhoto(source: thumbSource, recipe: lookForThumb(look), maxPixel: 200)
                    .frame(width: 64, height: 80)
                    .clipShape(.rect(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(isOn ? Theme.Darkroom.paper : .clear, lineWidth: 2))
                    .overlay(alignment: .topTrailing) {
                        if look.needsPro && !entitled { ProBadge().scaleEffect(0.8).padding(2) }
                    }
                Text(name)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(isOn ? Theme.Darkroom.ink : Theme.Darkroom.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(width: 72)
            }
            .animation(Motion.quick, value: isOn)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(name)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// The thumb shows the film and light; borders and crops do not read at this size.
    private func lookForThumb(_ look: EditRecipe) -> EditRecipe {
        var thumb = look
        thumb.frame = .none
        thumb.crop = .original
        return thumb
    }
}
