import SwiftData
import SwiftUI

/// My Library: favourite sounds, what played lately and the mixes you saved, then ideas for
/// what to try next.
struct LibraryView: View {
    @Environment(AppModel.self) private var model
    @Environment(Mixer.self) private var mixer
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \SavedMix.createdAt, order: .reverse) private var savedMixes: [SavedMix]
    @Query(sort: \NightSession.startedAt, order: .reverse) private var sessions: [NightSession]
    @State private var tab = LibraryTab.favorites
    @State private var notice: Notice?

    private var favorites: [Sound] { SoundLibrary.all.filter { model.isFavorite($0.id) } }

    /// The last few nights, one row per distinct set of sounds.
    private var recent: [NightSession] {
        var seen: [[MixSound]] = []
        return sessions.filter { session in
            guard !seen.contains(where: { MixSound.sameSounds($0, session.sounds) }) else { return false }
            seen.append(session.sounds)
            return true
        }
        .prefix(8)
        .map(\.self)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack {
                    Text("My Library")
                        .font(Theme.Typeface.greeting)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: Theme.Spacing.xs)
                    AvatarButton()
                }
                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(LibraryTab.allCases) { item in
                            Chip(title: item.rawValue, isSelected: tab == item) { tab = item }
                        }
                    }
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()

                switch tab {
                case .favorites: favoritesList
                case .recent: recentList
                case .mixes: mixesList
                }

                SectionHeader(title: "Find something you love")
                    .padding(.top, Theme.Spacing.md)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: dynamicTypeSize.isAccessibilitySize ? 1 : 2), spacing: Theme.Spacing.sm) {
                    DiscoverCard(title: "Create and save a mix", image: "icon-rain") { model.tab = .sounds }
                    DiscoverCard(title: "Mixes made for tonight", image: "icon-campfire") { model.tab = .home }
                    DiscoverCard(title: "Set a sleep timer", image: "dozy-asleep") { model.tab = .sleep }
                    DiscoverCard(title: "See your week", image: "dozy-rested") { model.tab = .insights }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
            .animation(Motion.quick, value: tab)
            .animation(Motion.animation(Motion.step, reduceMotion: reduceMotion), value: savedMixes.count)
            .sensoryFeedback(.selection, trigger: tab)
            .sensoryFeedback(.warning, trigger: savedMixes.count) { old, new in new < old }
        }
        .background(Theme.background)
        .noticeAlert($notice)
    }

    @ViewBuilder private var favoritesList: some View {
        if favorites.isEmpty {
            empty("No favorites yet", symbol: "heart", detail: "Touch and hold a sound on Sounds, then choose Add to favorites.")
        } else {
            SectionHeader(title: "Sounds (\(favorites.count))")
            SoundGrid(sounds: favorites)
        }
    }

    @ViewBuilder private var recentList: some View {
        if recent.isEmpty {
            empty("Nothing played yet", symbol: "clock", detail: "Nights you listen for more than a minute show up here.")
        } else {
            ForEach(recent) { session in
                MixRow(title: SoundLibrary.describe(session.sounds), sounds: session.sounds, timerMinutes: session.timerMinutes) {
                    let locked = session.sounds.contains { !model.canPlay(SoundLibrary.sound($0.id)) }
                    if locked {
                        model.presentsPaywall = true
                    } else {
                        mixer.load(session.sounds, timerMinutes: session.timerMinutes)
                        mixer.title = SoundLibrary.describe(session.sounds)
                        mixer.play()
                    }
                }
            }
        }
    }

    @ViewBuilder private var mixesList: some View {
        if savedMixes.isEmpty {
            empty("No saved mixes", symbol: "square.stack", detail: "Open the mixer from the bar above the tabs and tap Save mix.")
        } else {
            SectionHeader(title: "Mixes (\(savedMixes.count))")
            ForEach(savedMixes) { mix in
                MixRow(title: mix.name, sounds: mix.sounds, timerMinutes: mix.timerMinutes) {
                    Playback.start(mix, model: model, mixer: mixer)
                }
                .contextMenu {
                    Button("Delete mix", systemImage: "trash", role: .destructive) { delete(mix) }
                }
                .transition(Motion.rowTransition(reduceMotion: reduceMotion))
            }
        }
    }

    private func empty(_ title: String, symbol: String, detail: String) -> some View {
        ContentUnavailableView(title, systemImage: symbol, description: Text(detail))
    }

    private func delete(_ mix: SavedMix) {
        context.delete(mix)
        do {
            try context.save()
        } catch {
            notice = Notice(title: "Could not delete", message: "The mix is still saved. Try again.")
        }
    }
}
