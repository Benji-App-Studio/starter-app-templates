import SwiftUI

/// A film on one of our photos in a tall card: its name in serif italic over the foot of the
/// photo, a heart at the top, and "Try film" to pick a photo for it. The note sits underneath.
struct FilmCard: View {
    let film: FilmPreset
    let scene: String
    let isLoved: Bool
    let isLocked: Bool
    let onLove: () -> Void
    let onTry: () -> Void

    private let width: CGFloat = 176

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Button(action: onTry) {
                Color.clear
                    .frame(width: width, height: width * 1.36)
                    .overlay { ScenePhoto(name: scene, recipe: EditRecipe(presetID: film.id), maxPixel: 600) }
                    .overlay(alignment: .bottom) {
                        LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                            .frame(height: 110)
                    }
                    .overlay(alignment: .bottomLeading) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Text(film.name)
                                .font(.system(.title3, design: .serif, weight: .semibold).italic())
                                .foregroundStyle(Theme.Darkroom.paper)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                            Text("Try film")
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(Theme.Darkroom.paperInk)
                                .padding(.horizontal, Theme.Spacing.sm)
                                .padding(.vertical, 6)
                                .background(Theme.Darkroom.paper, in: .capsule)
                        }
                        .padding(Theme.Spacing.sm)
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    }
                    .clipShape(.rect(cornerRadius: Theme.Radius.cell))
                    .overlay(alignment: .topLeading) {
                        if isLocked { ProBadge().padding(Theme.Spacing.xs) }
                    }
                    // The photo itself lets touches through.
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Try \(film.name)")
            .accessibilityValue(isLocked ? "Pro" : "")
            .accessibilityHint(film.note)
            .overlay(alignment: .topTrailing) {
                GlyphButton(title: isLoved ? "Remove \(film.name) from loved" : "Love \(film.name)",
                            symbol: isLoved ? "heart.fill" : "heart",
                            font: .system(size: 16, weight: .semibold),
                            tint: isLoved ? Theme.accent : Theme.Darkroom.paper,
                            disc: .black.opacity(0.3), discSize: 34, action: onLove)
                    .padding(2)
            }

            Text(film.note)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
                .lineLimit(3, reservesSpace: false)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: width, alignment: .leading)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}
