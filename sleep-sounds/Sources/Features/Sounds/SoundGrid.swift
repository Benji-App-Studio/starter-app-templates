import SwiftUI

/// Sound tiles four to a row (two at the largest text sizes), wired to the mix and favourites.
struct SoundGrid: View {
    let sounds: [Sound]
    @Environment(AppModel.self) private var model
    @Environment(Mixer.self) private var mixer
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var notice: Notice?

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm, alignment: .top), count: dynamicTypeSize.isAccessibilitySize ? 2 : 4)
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: Theme.Spacing.lg) {
            ForEach(sounds) { sound in
                SoundTile(
                    sound: sound,
                    isInMix: mixer.volume(of: sound.id) != nil,
                    isFavorite: model.isFavorite(sound.id),
                    isLocked: !model.canPlay(sound),
                    onTap: { notice = Playback.tap(sound, model: model, mixer: mixer) },
                    onFavorite: { model.toggleFavorite(sound.id) }
                )
            }
        }
        .sensoryFeedback(.selection, trigger: mixer.sounds.count)
        .sensoryFeedback(.impact(weight: .light), trigger: model.favorites)
        .noticeAlert($notice)
    }
}
