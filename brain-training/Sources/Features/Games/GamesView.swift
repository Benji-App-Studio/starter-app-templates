import SwiftData
import SwiftUI

/// The Games tab: Pip's greeting, the game of the day, skill filters and the colourful library.
/// Areas picked in onboarding come first.
struct GamesView: View {
    @Environment(AppModel.self) private var model
    @Query private var results: [GameResult]
    @State private var filter: SkillCategory?

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Two tiles a row; one at accessibility sizes so titles and categories keep whole words.
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: typeSize.isAccessibilitySize ? 1 : 2)
    }

    private var facts: ProgressFacts { ProgressFacts(results: results, workouts: [], tests: []) }

    private var library: [GameKind] {
        let order = model.focusAreas
        return GameKind.allCases
            .filter { filter == nil || $0.category == filter }
            .sorted { (order.firstIndex(of: $0.category) ?? 0) < (order.firstIndex(of: $1.category) ?? 0) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    header
                    NavigationLink(value: GameKind.ofTheDay(.now)) {
                        GameOfDayCard(game: GameKind.ofTheDay(.now), best: facts.best(GameKind.ofTheDay(.now)))
                    }
                    .buttonStyle(PressStyle())
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .accessibilityIdentifier("game-of-day")

                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "All games")
                            .padding(.horizontal, Theme.Spacing.gutter)
                        CategoryChips(selection: $filter)
                        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                            ForEach(library) { game in
                                NavigationLink(value: game) {
                                    GameTile(game: game, best: facts.best(game), isLocked: !model.canPlay(game),
                                             isGameOfDay: GameKind.ofTheDay(.now) == game)
                                }
                                .buttonStyle(PressStyle())
                                .accessibilityIdentifier("tile-\(game.rawValue)")
                            }
                        }
                        .padding(.horizontal, Theme.Spacing.gutter)
                        .motion(Motion.quick, value: filter)
                    }
                }
                .padding(.vertical, Theme.Spacing.md)
            }
            .pageBackground()
            .statusBarScrim()
            .navigationDestination(for: GameKind.self) { game in
                GameDetailView(game: game)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var header: some View {
        HStack(spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(greeting)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                Text("Ready to \(Text("train").foregroundStyle(Theme.accent))?")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 0)
            Mascot(pose: .wave, size: Theme.Size.thumb + Theme.Spacing.md)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: .now) {
        case 5..<12: "Good morning"
        case 12..<18: "Good afternoon"
        default: "Good evening"
        }
    }
}
