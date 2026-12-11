import SwiftData
import SwiftUI

/// The Tools tab, like the reference: a big Metronome card, then the chord list and the chord
/// memory game side by side.
struct ToolsView: View {
    @Query private var results: [GameResult]
    @State private var path: [ToolRoute] = []
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stars = Progress.levelStars(results).values.reduce(0, +)
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text("Tools")
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, Theme.Spacing.xs)
                    ToolCard(kind: "Tool", title: "Metronome", detail: "Tempo, time signature, subdivisions and tap tempo.",
                             symbol: "metronome.fill", color: Theme.accent, isLarge: true) { path.append(.metronome) }
                        .accessibilityIdentifier("tools-metronome")
                    // Side by side like the reference; stacked at accessibility text sizes so the
                    // words in each card are never broken.
                    let pair = typeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(spacing: Theme.Spacing.md))
                        : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.md))
                    pair {
                        ToolCard(kind: "Tool", title: "Chords list", detail: "84 chords to see and hear.",
                                 symbol: "square.grid.3x3.fill", color: Theme.violet, isLarge: false) { path.append(.chords) }
                            .accessibilityIdentifier("tools-chords")
                        ToolCard(kind: "Game", title: "Visual training", detail: stars > 0 ? "\(stars) stars earned" : "Memorize chord shapes.",
                                 symbol: "eye.fill", color: Theme.ember, isLarge: false) { path.append(.gameSets) }
                            .accessibilityIdentifier("tools-game")
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ToolRoute.self) { route in
                switch route {
                case .metronome: MetronomeView()
                case .chords: ChordLibraryView()
                case .gameSets: ChordGameSetsView { path.append(.gameSet($0)) }
                case let .gameSet(id): ChordGameLevelsView(set: ChordSet.all.first { $0.id == id } ?? ChordSet.all[0])
                }
            }
        }
    }
}
