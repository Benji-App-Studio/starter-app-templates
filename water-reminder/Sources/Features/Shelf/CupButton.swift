import SwiftUI

/// One cup on the shelf: the cup drawn at its relative size and its amount.
struct CupButton: View {
    let preset: CupPreset
    let unit: VolumeUnit
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.xxs) {
                CupGlyph(amountMl: preset.amountMl)
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xxs) {
                    Text(Volume.value(preset.amountMl, in: unit), format: .number)
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                    Text(unit.symbol)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .lineLimit(1)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .frame(minWidth: Theme.Size.cupButtonWidth, minHeight: Theme.Size.hit)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityShowsLargeContentViewer()
        .accessibilityLabel("Add \(preset.label.lowercased()), \(Volume.amount(preset.amountMl, in: unit))")
    }
}
