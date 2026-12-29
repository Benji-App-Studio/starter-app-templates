import SwiftUI

/// One step: the pet on its cloud with its words typing on under it. The naming step adds the aside
/// and the field.
struct StoryBeatView: View {
    let beat: StoryBeat
    let name: String
    let skin: Skin
    let bake: FirstBake
    @Binding var nameText: String
    var nameFocused: FocusState<Bool>.Binding
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                // With the largest text and the keyboard up there is only room for the field.
                if !(isTyping && textSize.isAccessibilitySize) {
                    StoryArt(
                        pose: bake.isOn ? .baking : beat.pose, skin: skin, size: petSize,
                        showsRoom: beat.showsRoom, ovenIsOn: bake.isOn
                    )
                }
                TypedText(text: words, tint: bake.isOn ? Theme.onColor : Theme.onSky, wait: Motion.typeWait)
                    .font(Theme.Typeface.speech)
                    .tracking(Theme.Typeface.tracking)
                    .lineSpacing(Theme.Spacing.xxs)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: Theme.Size.storyLine)
                    .fixedSize(horizontal: false, vertical: true)
                    // New words start on a clean line instead of fading through the old ones.
                    .transaction { $0.animation = nil }
                    // Room for three lines, so the pet stands at one height through the story.
                    .frame(minHeight: beat.asks == .name ? nil : Theme.Size.storyWords, alignment: .top)
                if let note = beat.note, !isTyping {
                    Text(note)
                        .font(Theme.Typeface.aside)
                        .foregroundStyle(Theme.onSkySecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Theme.Spacing.xl)
                }
                if beat.asks == .name {
                    NameField(text: $nameText, focused: nameFocused, labelTint: Theme.onSky)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(.center, for: .alignment)
        // On a phone too short for all of it, the field wins over the pet.
        .defaultScrollAnchor(isTyping ? .bottom : .center, for: .sizeChanges)
        .animation(Motion.step, value: isTyping)
        // The oven's light may reach past the step's own space.
        .scrollClipDisabled(bake.isOn)
        .scrollDismissesKeyboard(.interactively)
        // With the keyboard up the step scrolls; the pet fades out under the progress line.
        .mask {
            VStack(spacing: 0) {
                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: Theme.Spacing.lg)
                Color.black
            }
            .padding(.top, bake.isOn ? -Theme.Size.storyPose : 0)
        }
    }

    /// The keyboard is up: the aside steps out too, so the pet and the field both fit.
    private var isTyping: Bool { nameFocused.wrappedValue }

    /// The words come first: the pet makes room for the keyboard and for the largest text.
    private var petSize: CGFloat {
        if isTyping { return Theme.Size.storyPoseTyping }
        return textSize.isAccessibilitySize ? Theme.Size.storyPoseBigText : Theme.Size.storyPose
    }

    private var words: String {
        if bake.isOn { return StoryConfig.bakingLine }
        if bake.hasLetGo { return StoryConfig.letGoLine }
        return RoomCopy.fill(beat.line, name: name)
    }
}
