import SwiftUI

/// In place of the plans when the App Store could not be reached: what happened, what to do, and
/// a retry. A glass panel the height of the two capsules, so the button below stays put.
struct PlansUnavailable: View {
    let onRetry: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // Side by side normally; at accessibility sizes Try again moves under the words.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .center, spacing: Theme.Spacing.md))
        layout {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Label("Plans did not load", systemImage: "wifi.exclamationmark")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text("Check that you are online, then try again. If it keeps happening, the App Store may be busy.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)

            Button(action: onRetry) {
                Text("Try again")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.capsule)
                    .glassEffect(.regular.tint(Theme.accent.opacity(Theme.Tint.selected)).interactive(), in: .capsule)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.optionHeight * 2 + Theme.Spacing.xs)
        .glassEffect(.regular, in: .rect(cornerRadius: Theme.Radius.row))
    }
}
