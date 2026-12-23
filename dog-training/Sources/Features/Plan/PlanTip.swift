import SwiftUI

/// The first look at My plan: a callout that points down at the path, with a caramel "Got it"
/// capsule that puts it away.
struct PlanTip: View {
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Mascot(pose: .reading, size: Theme.Size.thumb)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Let's start the journey!")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("This is your plan. It starts with short lessons, then practice. Tap the glowing step.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(action: onDismiss) {
                        Text("Got it")
                            .font(Theme.Typeface.callout.weight(.bold))
                            .foregroundStyle(Theme.onCaramel)
                            .padding(.horizontal, Theme.Spacing.lg)
                            .frame(minHeight: Theme.Size.segment)
                            .background(Theme.caramel, in: .capsule)
                            .frame(minHeight: Theme.Size.tapTarget)
                            .contentShape(.capsule)
                    }
                    .buttonStyle(PressStyle())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            CalloutPointer()
                .fill(Theme.surface)
                .frame(width: Theme.Size.pointer * 2, height: Theme.Size.pointer)
                .accessibilityHidden(true)
        }
        .compositingGroup()
        .shadow(color: Theme.shadow, radius: 16, y: 6)
    }
}
