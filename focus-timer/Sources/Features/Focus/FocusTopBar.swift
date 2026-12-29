import SwiftUI

/// The two quiet chips over a running session: what it is for, and the background sound.
struct FocusTopBar: View {
    @Environment(RoomStore.self) private var room
    let tag: String?
    let onTag: () -> Void
    let onSounds: () -> Void

    var body: some View {
        HStack {
            chip(tag ?? "ADD A TAG", action: onTag) {
                TagDot(color: tag.map(room.color) ?? Theme.nightVeil, ring: tag == nil ? Theme.onColor : Theme.ink)
            }
            .accessibilityHint("Changes what this session is for")
            Spacer(minLength: Theme.Spacing.sm)
            chip(room.state.ambience.title, action: onSounds) {
                Image(systemName: room.state.ambience.symbol)
                    .font(.system(size: 15, weight: .bold))
                    .contentTransition(.symbolEffect(.replace))
            }
            .accessibilityHint("Changes the background sound")
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .animation(Motion.quick, value: room.state.ambience)
        .animation(Motion.quick, value: tag)
    }

    private func chip(_ title: String, action: @escaping () -> Void, @ViewBuilder mark: () -> some View) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xs) {
                mark()
                Text(title)
                    .font(Theme.Typeface.label)
                    .lineLimit(1)
                    // Tags are short, so the words always show in full.
                    .fixedSize()
            }
            .foregroundStyle(Theme.onColor)
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.hit)
            .background(Capsule().fill(Theme.nightVeil))
            .overlay(Capsule().strokeBorder(Theme.nightLine, lineWidth: Theme.Stroke.thin))
            .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
    }
}
