import SwiftUI

/// One move in the player's list: the pose, the name, where it stands, and its form tip.
struct MovesSheetRow: View {
    enum State {
        case done, now, next, later

        var label: String? {
            switch self {
            case .done: "Done"
            case .now: "Now"
            case .next: "Next up"
            case .later: nil
            }
        }
    }

    let move: Move
    let partner: Partner
    let state: State
    let onGo: () -> Void
    let onInfo: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onGo) {
                HStack(spacing: Theme.Spacing.md) {
                    if !typeSize.isAccessibilitySize {
                        PartnerArt(partner: partner, pose: move.exercise.rawValue, stage: false)
                            .frame(width: 48, height: 48)
                            .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.control))
                            .opacity(state == .done ? 0.5 : 1)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        if let label = state.label {
                            HStack(spacing: Theme.Spacing.xxs) {
                                if state == .done {
                                    Image(systemName: "checkmark.circle.fill").accessibilityHidden(true)
                                }
                                Text(label)
                            }
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(tint)
                        }
                        Text(move.exercise.title)
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(state == .done ? Theme.secondary : Theme.ink)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint("Goes to this move")
            Button(action: onInfo) {
                Image(systemName: "info.circle")
                    .font(.title3)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("How to do \(move.exercise.title)")
        }
        .listRowInsets(EdgeInsets(top: Theme.Spacing.xs, leading: Theme.Spacing.md, bottom: Theme.Spacing.xs, trailing: Theme.Spacing.xs))
        .listRowBackground(state == .now ? Theme.accentSoft : Theme.surface)
    }

    private var tint: Color {
        switch state {
        case .done: Theme.done
        case .now: Theme.accent
        case .next, .later: Theme.secondary
        }
    }
}
