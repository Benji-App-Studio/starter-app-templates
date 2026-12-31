import SwiftUI

/// Over the foot of the photo: no film, the film's name, and a heart to keep it in Films.
struct FilmLine: View {
    let film: FilmPreset
    let isLoved: Bool
    let onClear: () -> Void
    let onLove: () -> Void

    private var isOriginal: Bool { film.id == FilmCatalog.original.id }

    var body: some View {
        HStack {
            GlyphButton(title: "No film", symbol: "circle.slash", font: .title3, tint: Theme.Darkroom.paper, action: onClear)
                .opacity(isOriginal ? 0.4 : 1)
                .disabled(isOriginal)
            Text(film.name)
                .font(.system(.title2, design: .serif, weight: .regular))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .id(film.id)
                .transition(Uncovered())
                .frame(maxWidth: .infinity)
                .animation(Motion.quick, value: film.id)
            GlyphButton(title: isLoved ? "Remove from loved films" : "Love this film",
                        symbol: isLoved ? "heart.fill" : "heart",
                        font: .title3, tint: Theme.Darkroom.paper, action: onLove)
                .opacity(isOriginal ? 0 : 1)
                .disabled(isOriginal)
        }
        .foregroundStyle(Theme.Darkroom.paper)
        .padding(.horizontal, Theme.Spacing.xxs)
        // The foot of the photo can be paper itself (an instant border), so the line sits on a band.
        .background(Theme.Darkroom.scrim, in: .capsule)
        .padding(Theme.Spacing.xs)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
