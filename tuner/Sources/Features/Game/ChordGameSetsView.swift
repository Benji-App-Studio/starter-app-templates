import SwiftData
import SwiftUI

/// The nine chord sets, each with its four chords and stars out of 15. The first set is free.
struct ChordGameSetsView: View {
    let onOpen: (Int) -> Void

    @Environment(AppModel.self) private var model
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
                        HStack(spacing: Theme.Spacing.md) {
                            ChordDiagram(shape: ChordLibrary.chord(named: set.chords[0]), leftHanded: model.leftHanded, showsFingers: false)
                                .frame(width: Theme.Size.thumb)
                                .opacity(isOpen ? 1 : 0.5)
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
                            Spacer(minLength: Theme.Spacing.xs)
                            // The badge sits over the stars so it never squeezes the title or chords.
                            VStack(alignment: .trailing, spacing: Theme.Spacing.xs) {
                                if !isOpen { ProBadge() }
                                Label("\(earned)/\(GameLevel.all.count * 3)", systemImage: "star.fill")
                                    .font(Theme.Typeface.caption.weight(.bold).monospacedDigit())
                                    .foregroundStyle(earned > 0 ? Theme.gold : Theme.muted)
                            }
                            .fixedSize()
                        }
                        .padding(Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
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
