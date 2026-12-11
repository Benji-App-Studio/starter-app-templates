import SwiftUI

/// "Learn the chords": a big chord box, play to hear it, finger numbers on or off, and a scroller
/// of roots over a row of chord kinds. Every chord is free.
struct ChordLibraryView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var root = 0
    @State private var quality: ChordQuality = .major
    @State private var showsFingers = true
    @State private var player = ChordPlayer()
    @State private var plays = 0

    private var shape: ChordShape { ChordLibrary.chord(root: root, quality: quality) }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                VStack(spacing: Theme.Spacing.md) {
                    Text(shape.name)
                        .font(Theme.Typeface.note)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.opacity)
                        .accessibilityIdentifier("chord-name")
                    ChordDiagram(shape: shape, leftHanded: model.leftHanded, showsFingers: showsFingers)
                        .frame(width: Theme.Size.chordDiagram)
                        .id(shape.name)
                        .transition(.opacity)
                    HStack(spacing: Theme.Spacing.lg) {
                        Button { showsFingers.toggle() } label: {
                            Image(systemName: showsFingers ? "hand.raised.fingers.spread.fill" : "hand.raised.fingers.spread")
                                .font(Theme.Typeface.title3)
                                .foregroundStyle(showsFingers ? Theme.accent : Theme.muted)
                                .frame(width: Theme.Size.tapTarget + Theme.Spacing.sm, height: Theme.Size.tapTarget + Theme.Spacing.sm)
                                .background(Theme.well, in: .circle)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Finger numbers")
                        .accessibilityValue(showsFingers ? "Shown" : "Hidden")
                        Button(action: play) {
                            Image(systemName: "play.fill")
                                .font(Theme.Typeface.title2)
                                .foregroundStyle(Theme.onAccent)
                                .frame(width: Theme.Size.thumb + Theme.Spacing.md, height: Theme.Size.thumb + Theme.Spacing.md)
                                .background(Theme.accent, in: .circle)
                                .neonGlow(Theme.accent)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel("Play \(shape.name)")
                        .accessibilityIdentifier("chord-play")
                    }
                }
                .frame(maxWidth: .infinity)
                .card(padding: Theme.Spacing.lg)
                .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: shape.name)

                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(ChordLibrary.roots.indices, id: \.self) { index in
                            chip(ChordLibrary.roots[index], isOn: root == index, color: Theme.success) { root = index }
                                .accessibilityIdentifier("root-\(ChordLibrary.roots[index])")
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                }
                .scrollIndicators(.hidden)
                .padding(.horizontal, -Theme.Spacing.gutter)
                FlowLayout(spacing: Theme.Spacing.xs) {
                    ForEach(ChordQuality.allCases) { item in
                        chip(item.label, isOn: quality == item, color: Theme.accent) { quality = item }
                            .accessibilityIdentifier("quality-\(item.rawValue)")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationTitle("Learn the chords")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: shape.name)
        .sensoryFeedback(.impact(weight: .light), trigger: plays)
    }

    private func chip(_ title: String, isOn: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(isOn ? Theme.background : Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minWidth: Theme.Size.tapTarget + Theme.Spacing.xs, minHeight: Theme.Size.tapTarget)
                .background(isOn ? color : Theme.surface, in: .capsule)
                .overlay(Capsule().stroke(isOn ? .clear : Theme.hairline, lineWidth: Theme.Stroke.hairline))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: isOn)
    }

    private func play() {
        player.strum(frequencies: shape.frequencies(a4: model.a4))
        plays += 1
    }
}
