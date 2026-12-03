import SwiftData
import SwiftUI

/// Sounds: the library as a grid under filter chips, and the mixes, ready-made and saved.
struct SoundsView: View {
    @Environment(AppModel.self) private var model
    @Environment(Mixer.self) private var mixer
    @Query(sort: \SavedMix.createdAt, order: .reverse) private var savedMixes: [SavedMix]
    @State private var section = SoundsSection.sounds
    @State private var favoritesOnly = false

    private var shownSounds: [Sound] {
        if favoritesOnly { return SoundLibrary.all.filter { model.isFavorite($0.id) } }
        if let category = model.soundsFilter { return SoundLibrary.sounds(in: category) }
        return SoundLibrary.all
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                // Side by side, or stacked at the largest text sizes, never split mid-word.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Theme.Spacing.lg) {
                        sectionTitles
                        Spacer(minLength: 0)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        sectionTitles
                    }
                }
                switch section {
                case .sounds: sounds
                case .mixes: mixes
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            .animation(Motion.quick, value: section)
            .sensoryFeedback(.selection, trigger: section)
            .sensoryFeedback(.selection, trigger: model.soundsFilter)
            .sensoryFeedback(.selection, trigger: favoritesOnly)
        }
        .background(Theme.background)
    }

    @ViewBuilder private var sectionTitles: some View {
        ForEach(SoundsSection.allCases) { item in
            Button(item.rawValue) { section = item }
                .font(Theme.Typeface.hero)
                .foregroundStyle(section == item ? Theme.ink : Theme.muted)
                .lineLimit(1)
                .fixedSize()
                .frame(minHeight: Theme.Size.tapTarget)
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(section == item ? [.isSelected, .isHeader] : .isHeader)
        }
    }

    private var sounds: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    Chip(title: "All", isSelected: !favoritesOnly && model.soundsFilter == nil) {
                        favoritesOnly = false
                        model.soundsFilter = nil
                    }
                    Chip(title: "My", systemImage: "heart.fill", isSelected: favoritesOnly) {
                        favoritesOnly = true
                        model.soundsFilter = nil
                    }
                    ForEach(SoundCategory.allCases) { category in
                        Chip(title: category.title, isSelected: !favoritesOnly && model.soundsFilter == category) {
                            favoritesOnly = false
                            model.soundsFilter = category
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
            .scrollClipDisabled()

            if shownSounds.isEmpty {
                ContentUnavailableView(
                    "No favorites yet",
                    systemImage: "heart",
                    description: Text("Touch and hold a sound, then choose Add to favorites.")
                )
            } else {
                SoundGrid(sounds: shownSounds)
            }
        }
    }

    private var mixes: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            SectionHeader(title: "Made for tonight")
            ForEach(MixLibrary.all) { mix in
                MixRow(title: mix.title, sounds: mix.sounds, timerMinutes: mix.timerMinutes, cover: mix.cover, isLocked: !(model.entitled || mix.isFree)) {
                    Playback.start(mix, model: model, mixer: mixer)
                }
            }
            SectionHeader(title: "Your mixes (\(savedMixes.count))")
                .padding(.top, Theme.Spacing.md)
            if savedMixes.isEmpty {
                Text("Open the mixer from the bar above the tabs and tap Save mix to keep one here.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            }
            ForEach(savedMixes) { mix in
                MixRow(title: mix.name, sounds: mix.sounds, timerMinutes: mix.timerMinutes) {
                    Playback.start(mix, model: model, mixer: mixer)
                }
            }
        }
    }
}
