import SwiftData
import SwiftUI

/// The nine chord sets, each with its four chords and stars out of 15. The first set is free.
struct ChordGameSetsView: View {
    let onOpen: (Int) -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Number, words and stars side by side; stacked at accessibility sizes so the words keep the width.
    private var rowLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.md))
    }
    @Query private var results: [GameResult]

    var body: some View {
        let stars = Progress.levelStars(results)
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                Text("Learn to recognise chord shapes at a glance. Each set has five levels.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(ChordSet.all) { set in
                    let earned = GameLevel.all.reduce(0) { $0 + (stars[Progress.levelKey(set: set.id, level: $1.index)] ?? 0) }
                    let isOpen = model.canPlay(set)
                    Button {
                        if isOpen { onOpen(set.id) } else { model.presentPaywall() }
                    } label: {
                        rowLayout {
                            Text("\(set.id)")
                                .font(Theme.Typeface.title2.monospacedDigit())
                                .foregroundStyle(Theme.ink)
                                .frame(width: Theme.Size.levelIcon + Theme.Spacing.xs, height: Theme.Size.levelIcon + Theme.Spacing.xs)
                                .background(
                                    LinearGradient(colors: [Theme.violet, Theme.violet.opacity(0.6)], startPoint: .top, endPoint: .bottom),
                                    in: .circle
                                )
                                .neonGlow(Theme.violet, radius: Theme.glowRadius / 2, isOn: isOpen)
                                .opacity(isOpen ? 1 : 0.5)
                                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(set.title)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text(set.subtitle)
                                    .font(Theme.Typeface.callout.monospaced())
                                    .foregroundStyle(Theme.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            if !typeSize.isAccessibilitySize { Spacer(minLength: Theme.Spacing.xs) }
                            // The badge sits over the stars so it never squeezes the title or chords.
                            VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: Theme.Spacing.xs) {
                                if !isOpen { ProBadge() }
                                Label("\(earned)/\(GameLevel.all.count * 3)", systemImage: "star.fill")
                                    .font(Theme.Typeface.caption.weight(.bold).monospacedDigit())
                                    .foregroundStyle(earned > 0 ? Theme.gold : Theme.muted)
                            }
                            .fixedSize()
                        }
                        .padding(Theme.Spacing.sm)
                        .padding(.trailing, Theme.Spacing.xs)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            LinearGradient(colors: [Theme.violetDeep, Theme.surface], startPoint: .leading, endPoint: .trailing),
                            in: .rect(cornerRadius: Theme.Radius.card + Theme.Spacing.xs)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.card + Theme.Spacing.xs)
                                .stroke(Theme.violet.opacity(0.35), lineWidth: Theme.Stroke.hairline)
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("set-\(set.id)")
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationTitle("Chords")
        .navigationBarTitleDisplayMode(.inline)
    }
}
