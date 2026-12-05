import SwiftUI

/// The feed's three ways out: the topic pill on the left, themes and profile on the right.
/// Liquid Glass, tinted to suit the card behind it.
struct FeedBottomBar: View {
    let topic: String
    let lightText: Bool
    let onTopics: () -> Void
    let onThemes: () -> Void
    let onProfile: () -> Void

    private var tint: Color { lightText ? .black.opacity(0.25) : .white.opacity(0.3) }

    var body: some View {
        GlassEffectContainer(spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.sm) {
                Button(action: onTopics) {
                    Label(topic, systemImage: "square.grid.2x2")
                        .font(Theme.Typeface.subheadline.weight(.medium))
                        .lineLimit(1)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(height: Theme.Size.feedButton)
                        .contentShape(.rect)
                }
                .glassEffect(.regular.tint(tint).interactive(), in: .rect(cornerRadius: Theme.Radius.control))
                .accessibilityLabel("Topic: \(topic)")
                .accessibilityHint("Opens the topics")

                Spacer(minLength: Theme.Spacing.sm)

                Button("Themes", systemImage: "paintbrush", action: onThemes)
                    .labelStyle(.iconOnly)
                    .frame(width: Theme.Size.feedButton, height: Theme.Size.feedButton)
                    .contentShape(.rect)
                    .glassEffect(.regular.tint(tint).interactive(), in: .rect(cornerRadius: Theme.Radius.control))
                Button("Profile", systemImage: "person", action: onProfile)
                    .labelStyle(.iconOnly)
                    .frame(width: Theme.Size.feedButton, height: Theme.Size.feedButton)
                    .contentShape(.rect)
                    .glassEffect(.regular.tint(tint).interactive(), in: .rect(cornerRadius: Theme.Radius.control))
            }
        }
        .font(.body.weight(.medium))
        .foregroundStyle(lightText ? Color.white : Color(hex: 0x1D2B22))
        .buttonStyle(.plain)
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }
}
