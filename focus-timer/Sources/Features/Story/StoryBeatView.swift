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
                // The heading slot is kept on every beat, empty or not, so the pet and its cloud
                // stand at one height through the whole story and only the words change.
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(Array(above.enumerated()), id: \.offset) { _, text in
                        line(text)
                    }
                }
                .frame(minHeight: Theme.Size.storyHeading, alignment: .bottom)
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
                    NameField(text: $nameText, focused: nameFocused, labelTint: Theme.onSky)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xl)
            .padding(.bottom, Theme.Spacing.lg)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        // With the keyboard up the beat scrolls; the pet fades out under the top edge instead
        // of running under the status bar and the Dynamic Island.
        .mask {
            VStack(spacing: 0) {
                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: Theme.Spacing.xl)
                Color.black
            }
        }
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
