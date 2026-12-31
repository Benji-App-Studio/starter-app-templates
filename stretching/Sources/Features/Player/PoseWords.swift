import SwiftUI

/// What to do now, on the floor in front of Noa: get in or hold, the pose, and her words.
struct PoseWords: View {
    let part: ClassPart
    /// The line she says now. Without one, the instruction of the pose stays.
    let caption: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            WrittenText(text: stateLine)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.Player.accent)
                .lineLimit(1)
            WrittenText(text: part.pose.name)
                .font(Theme.Typeface.pose)
                .foregroundStyle(Theme.Player.ink)
                .accessibilityAddTraits(.isHeader)
            // Three lines stay free, so nothing moves when Noa says a short or a long line.
            ZStack(alignment: .top) {
                Text(" ").lineLimit(typeSize.isAccessibilitySize ? 5 : 3, reservesSpace: true)
                    .accessibilityHidden(true)
                WrittenText(text: caption ?? part.pose.cue, delay: 0.1)
            }
            .font(Theme.Typeface.body)
            .foregroundStyle(Theme.Player.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var stateLine: String {
        switch (part.kind, part.side) {
        case (.move, _): part.poseIndex == 0 ? "First, get into" : "Next, get into"
        case (.turn, _): "Turn to the other side"
        case (.hold, 1?): "Hold, first side"
        case (.hold, 2?): "Hold, second side"
        case (.hold, _): "Hold"
        }
    }
}
