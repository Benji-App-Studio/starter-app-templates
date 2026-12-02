import SwiftUI

/// Nothing logged yet today: an empty glass, one sentence, one action.
struct EmptyLogView: View {
    let unit: VolumeUnit
    let onLogGlass: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.md) {
            StillGlass(level: 0)
                .frame(width: Theme.Size.emptyGlass)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Tap a cup below each time you drink and the glass fills up.")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Log a glass (\(Volume.amount(Volume.glassMl, in: unit)))", action: onLogGlass)
                    .font(Theme.Typeface.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.accentInk)
                    .frame(minHeight: Theme.Size.hit)
                    .buttonStyle(.borderless)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
}
