import SwiftUI

/// The cups themselves, smallest first, then Custom, 8 pt apart. Scrolls sideways when they do not all fit;
/// the next cup peeks past the edge.
struct CupRow: View {
    let unit: VolumeUnit
    let onPour: (Int) -> Void
    let onCustom: () -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(CupConfig.presets(for: unit)) { preset in
                    CupButton(preset: preset, unit: unit) { onPour(preset.amountMl) }
                }
                Button("Custom amount", systemImage: "plus", action: onCustom)
                    .labelStyle(.iconOnly)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                    .frame(width: Theme.Size.hit, height: Theme.Size.hit)
                    .contentShape(.rect)
                    .buttonStyle(PressStyle())
                    .accessibilityShowsLargeContentViewer()
            }
            .padding(.horizontal, Theme.Spacing.xs)
        }
        .scrollIndicators(.hidden)
    }
}
