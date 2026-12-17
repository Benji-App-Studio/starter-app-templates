import SwiftData
import SwiftUI

/// The five levels of one chord set: purple Learn cards and orange Practice cards, each with its
/// stars. A level opens once the one before has been played.
struct ChordGameLevelsView: View {
    let set: ChordSet

    @Query private var results: [GameResult]
    @State private var launch: GameLaunch?

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Icon, words and stars side by side; stacked at accessibility sizes so the words keep the width.
    private var rowLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }

    var body: some View {
        let stars = Progress.levelStars(results)
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                Text(set.subtitle)
                    .font(Theme.Typeface.title3.monospaced())
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ForEach(GameLevel.all) { level in
                    let earned = stars[Progress.levelKey(set: set.id, level: level.index)]
                    let isOpen = level.index == 0 || stars[Progress.levelKey(set: set.id, level: level.index - 1)] != nil
                    levelCard(level, earned: earned, isOpen: isOpen)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationTitle(set.title)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $launch) { item in
            ChordGameView(set: item.set, level: item.level) { next in
                launch = next.map { GameLaunch(set: set, level: $0) }
            }
        }
    }

    private func levelCard(_ level: GameLevel, earned: Int?, isOpen: Bool) -> some View {
        let isLearn = level.kind == .learn
        let color = isLearn ? Theme.violet : Theme.ember
        return Button { launch = GameLaunch(set: set, level: level) } label: {
            rowLayout {
                Image(systemName: isOpen ? (isLearn ? "graduationcap.fill" : "stopwatch.fill") : "lock.fill")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(isOpen ? Theme.ink : Theme.muted)
                    .frame(width: Theme.Size.levelIcon + Theme.Spacing.xs, height: Theme.Size.levelIcon + Theme.Spacing.xs)
                    .background(isOpen ? color : Theme.well, in: .circle)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text(level.title)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Text("\(level.difficulty) · \(level.chordCount) chords\(level.secondsPerQuestion.map { " · \($0)\u{00A0}s each" } ?? "")")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                if !typeSize.isAccessibilitySize { Spacer(minLength: Theme.Spacing.xs) }
                StarsRow(earned: earned ?? 0, size: Theme.Typeface.callout)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(colors: [(isOpen ? color : Theme.well).opacity(0.25), Theme.surface], startPoint: .leading, endPoint: .trailing),
                in: .rect(cornerRadius: Theme.Radius.card + Theme.Spacing.xs)
            )
            .overlay(RoundedRectangle(cornerRadius: Theme.Radius.card + Theme.Spacing.xs).stroke(isOpen ? color.opacity(0.5) : Theme.hairline, lineWidth: Theme.Stroke.hairline))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(!isOpen)
        .accessibilityElement(children: .combine)
        .accessibilityHint(isOpen ? "" : "Play the level before to open it")
        .accessibilityIdentifier("level-\(level.index)")
    }
}
