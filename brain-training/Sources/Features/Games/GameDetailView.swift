import SwiftData
import SwiftUI

/// One game: art, what it trains, the stage ladder for your best, how to play, recent scores and
/// Play (or Unlock when it's a Pro game).
struct GameDetailView: View {
    let game: GameKind

    @Environment(AppModel.self) private var model
    @Query private var results: [GameResult]
    @State private var isPlaying = false
    @AppStorage("howto.seen") private var seenHowTo = ""
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Art beside the text normally; above it at accessibility sizes so the tagline keeps whole words.
    private var heroLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }

    /// Score and stage side by side; stacked at accessibility sizes so the stage name stays whole.
    private var stageLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout())
    }

    init(game: GameKind) {
        self.game = game
        let id = game.rawValue
        _results = Query(filter: #Predicate<GameResult> { $0.gameID == id },
                         sort: \GameResult.playedAt, order: .reverse)
    }

    private var best: Int { results.map(\.score).max() ?? 0 }
    private var stage: ScoreStage { ScoreStage.stage(for: best, in: game) }
    private var canPlay: Bool { model.canPlay(game) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                hero
                stageCard
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionHeader(title: "How to play")
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        ForEach(Array(game.howTo.enumerated()), id: \.offset) { index, line in
                            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                                Text("\(index + 1)")
                                    .font(Theme.Typeface.badge)
                                    .foregroundStyle(.white)
                                    .frame(width: Theme.Size.icon, height: Theme.Size.icon)
                                    .background(game.category.tile, in: .circle)
                                Text(line)
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .card()
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionHeader(title: "Trains")
                    FlowChips(items: game.skills, color: game.category.color)
                }
                if !results.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "Recent scores")
                        VStack(spacing: 0) {
                            ForEach(results.prefix(5)) { result in
                                ResultRow(result: result)
                                if result.id != results.prefix(5).last?.id {
                                    Divider().overlay(Theme.hairline)
                                }
                            }
                        }
                        .card(padding: Theme.Spacing.xs)
                    }
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle(game.title)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) {
                if canPlay {
                    PrimaryButton(title: best > 0 ? "Play again" : "Play") { isPlaying = true }
                        .accessibilityIdentifier("detail-play")
                } else {
                    PrimaryButton(title: "Unlock with Pro") { model.presentPaywall() }
                        .accessibilityIdentifier("detail-unlock")
                    Text("Free on the day it's the game of the day.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.sm)
            .dynamicTypeSize(...Theme.denseTypeLimit)
            .background(Theme.background)
        }
        .fullScreenCover(isPresented: $isPlaying) {
            GamePlayView(game: game, best: best, showHowTo: !seenHowTo.contains(game.rawValue),
                         onFinish: { isPlaying = false }, onExit: { isPlaying = false })
                .onAppear { if !seenHowTo.contains(game.rawValue) { seenHowTo += "," + game.rawValue } }
        }
    }

    private var hero: some View {
        heroLayout {
            GameArt(game: game, size: Theme.Size.smallArt + Theme.Spacing.md)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Label(game.category.title, systemImage: game.category.symbol)
                    .font(Theme.Typeface.badge)
                    .foregroundStyle(game.category.color)
                Text(game.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                Text(game.tagline)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Text(rulesLine)
                    .font(Theme.Typeface.small.weight(.semibold))
                    .foregroundStyle(Theme.muted)
            }
        }
    }

    private var rulesLine: String {
        if let lives = game.lives { return "\(lives) hearts · \(FlashGridGame.lastLevel) levels" }
        return "\(game.seconds ?? 0) seconds"
    }

    private var stageCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            stageLayout {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Best score")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                    Text(best, format: .number)
                        .font(Theme.Typeface.stat)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .accessibilityIdentifier("detail-best")
                }
                if !typeSize.isAccessibilitySize {
                    Spacer()
                }
                Label(stage.title, systemImage: "shield.fill")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(stage.color)
            }
            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(ScoreStage.allCases, id: \.self) { item in
                    Capsule()
                        .fill(item <= stage ? item.color : Theme.track)
                        .frame(height: Theme.Size.progressBar)
                }
            }
            .accessibilityHidden(true)
            if let next = ScoreStage(rawValue: stage.rawValue + 1) {
                Text("\(next.threshold(for: game).formatted()) to reach \(next.title)")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            } else {
                Text("Top stage reached")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
