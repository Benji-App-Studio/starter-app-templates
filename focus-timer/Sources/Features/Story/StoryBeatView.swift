import SwiftUI

/// One beat: the pet on its cloud with its words under it. On the naming beat the first line is a
/// heading above the pet ("OH! YOU SPOTTED ME"), then the question, the aside and the field.
struct StoryBeatView: View {
    let beat: StoryBeat
    let name: String
    let skin: Skin
    @Binding var nameText: String
    var nameFocused: FocusState<Bool>.Binding

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                ForEach(Array(above.enumerated()), id: \.offset) { _, text in
                    line(text)
                }
                StoryArt(art: beat.art, pose: beat.pose, skin: skin)
                VStack(spacing: Theme.Spacing.lg) {
                    ForEach(Array(below.enumerated()), id: \.offset) { _, text in
                        line(text)
                    }
                }
                if let note = beat.note {
                    Text(note)
                        .font(Theme.Typeface.aside)
                        .foregroundStyle(Theme.onSkySecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Theme.Spacing.xl)
                        .padding(.top, Theme.Spacing.xs)
                }
                if beat.asksName {
                    NameField(text: $nameText, focused: nameFocused)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xl)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .defaultScrollAnchor(.center)
    }

    private var lines: [String] {
        beat.lines.map { RoomCopy.fill($0, name: name) }
    }

    private var above: [String] { beat.asksName ? Array(lines.prefix(1)) : [] }
    private var below: [String] { beat.asksName ? Array(lines.dropFirst()) : lines }

    private func line(_ text: String) -> some View {
        Text(text)
            .font(Theme.Typeface.speech)
            .tracking(Theme.Typeface.tracking)
            .lineSpacing(Theme.Spacing.xxs)
            .foregroundStyle(Theme.onSky)
            .multilineTextAlignment(.center)
            .frame(maxWidth: Theme.Size.storyLine)
            .fixedSize(horizontal: false, vertical: true)
    }
}
