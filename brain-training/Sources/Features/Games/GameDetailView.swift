import SwiftData
import SwiftUI

/// One game: art, best score against the next target, the stage ladder, how to play, the skills
/// it boosts, recent scores and Play (or Unlock when it's a Pro game).
struct GameDetailView: View {
    let game: GameKind

    @Environment(AppModel.self) private var model
    @Query private var results: [GameResult]
    @State private var isPlaying = false
    @AppStorage("howto.seen") private var seenHowTo = ""
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .caption) private var emblemSize: CGFloat = 18

    /// Art beside the text normally; above it at accessibility sizes so the tagline keeps whole words.
    private var heroLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.md))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }

    /// Score columns (and stage names) side by side; stacked at accessibility sizes so every number
    /// and name stays whole.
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
                scoreCard
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    SectionHeader(title: "How to play")
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        ForEach(Array(game.howTo.enumerated()), id: \.offset) { index, line in
                            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                                Text("\(index + 1)")
                                    .font(Theme.Typeface.badge)
                                    .foregroundStyle(.white)
                                    .frame(width: Theme.Size.icon, height: Theme.Size.icon)
                                    .dynamicTypeSize(...Theme.denseTypeLimit)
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
                    SectionHeader(title: "Skills you boost")
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        ForEach(game.boosts, id: \.title) { boost in
                            boostRow(boost)
                        }
                    }
                    .card()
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
        .pageBackground()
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
            .bottomBarBackground()
        }
        .fullScreenCover(isPresented: $isPlaying) {
            GamePlayView(game: game, best: best, showHowTo: !seenHowTo.contains(game.rawValue),
                         onFinish: { isPlaying = false }, onExit: { isPlaying = false })
                .onAppear { if !seenHowTo.contains(game.rawValue) { seenHowTo += "," + game.rawValue } }
        }
    }

    private var hero: some View {
        heroLayout {
            GameArt(game: game, size: Theme.Size.smallArt + Theme.Spacing.xl)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Label {
                    Text(game.category.title)
                } icon: {
                    Image(decorative: game.category.emblem)
                        .resizable()
                        .scaledToFit()
                        .frame(width: emblemSize, height: emblemSize)
                }
                .font(Theme.Typeface.badge)
                .foregroundStyle(game.category.color)
                Text(game.title)
                    .font(Theme.Typeface.hero)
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
        if let lives = game.lives { return "\(lives) hearts, \(FlashGridGame.lastLevel) levels" }
        return "\(game.seconds ?? 0) seconds"
    }

    /// The next stage's threshold, the score to beat next.
    private var nextStage: ScoreStage? { ScoreStage(rawValue: stage.rawValue + 1) }

    /// Best score, the trophy and the next target side by side, as in the reference; then the
    /// stage ladder under "Your progress".
    private var scoreCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            stageLayout {
                scoreColumn(title: "Best score", value: best.formatted(), color: Theme.ink, alignment: .leading)
                    .accessibilityIdentifier("detail-best")
                if !typeSize.isAccessibilitySize {
                    Spacer(minLength: Theme.Spacing.xs)
                    Image(decorative: "trophy")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Theme.Size.thumb, height: Theme.Size.thumb)
                    Spacer(minLength: Theme.Spacing.xs)
                }
                scoreColumn(title: "Next target", value: nextStage.map { $0.threshold(for: game).formatted() } ?? "Top",
                            color: Theme.gold, alignment: typeSize.isAccessibilitySize ? .leading : .trailing)
            }
            Divider().overlay(Theme.hairline)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Your progress")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: Theme.Spacing.xxs) {
                    ForEach(ScoreStage.allCases, id: \.self) { item in
                        Capsule()
                            .fill(item <= stage ? item.color : Theme.track)
                            .frame(height: Theme.Size.progressBar)
                    }
                }
                .accessibilityHidden(true)
                stageLayout {
                    Label(stage.title, systemImage: "shield.fill")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(stage.color)
                    if !typeSize.isAccessibilitySize {
                        Spacer(minLength: Theme.Spacing.xs)
                    }
                    if let nextStage {
                        Text("\(nextStage.title) at \(nextStage.threshold(for: game).formatted())")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    } else {
                        Text("Top stage reached")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.muted)
                    }
                }
            }
        }
        .card(padding: Theme.Spacing.lg)
        .accessibilityElement(children: .combine)
    }

    private func scoreColumn(title: String, value: String, color: Color, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            Text(value)
                .font(Theme.Typeface.stat)
                .monospacedDigit()
                .foregroundStyle(color)
        }
    }

    /// One "Skills you boost" row: a symbol on the skill's soft colour, the name and what it is for.
    private func boostRow(_ boost: SkillBoost) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            Image(systemName: boost.symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(game.category.color)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .dynamicTypeSize(...Theme.denseTypeLimit)
                .background(game.category.soft, in: .rect(cornerRadius: Theme.Radius.small))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(boost.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(boost.detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}
