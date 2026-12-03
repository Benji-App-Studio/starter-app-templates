import SwiftUI

/// One beat: the first line above the pet, the rest below, an optional note and name field.
struct StoryBeatView: View {
    let beat: StoryBeat
    let name: String
    let skin: Skin
    @Binding var nameText: String
    var nameFocused: FocusState<Bool>.Binding

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                if let first = lines.first {
                    line(first)
                }
                StoryArt(art: beat.art, pose: beat.pose, skin: skin)
                ForEach(Array(lines.dropFirst().enumerated()), id: \.offset) { _, text in
                    line(text)
                }
                if let note = beat.note {
                    Text(note)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.onSkySecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Theme.Spacing.lg)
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

    private func line(_ text: String) -> some View {
        Text(text)
            .font(Theme.Typeface.speech)
            .foregroundStyle(Theme.onSky)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
    }
}
