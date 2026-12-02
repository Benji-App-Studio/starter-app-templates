import SwiftUI

/// The next glass as a row to tap, set in a pale pool of water on the page: "Pour your first glass,
/// 250 ml". It pours one standard glass through the drink log, so Undo, the haptic and the glass's
/// swell all follow, as from the shelf.
struct NextGlassRow: View {
    let title: String
    let unit: VolumeUnit
    let action: () -> Void

    private var amount: String { Volume.amount(Volume.glassMl, in: unit) }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "plus")
                    .font(Theme.Typeface.body.weight(.semibold))
                    .foregroundStyle(Theme.accentInk)
                    .frame(width: Theme.Size.symbolColumn)
                Text(title)
                    .font(Theme.Typeface.body.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(amount)
                    .font(Theme.Typeface.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .fixedSize()
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.row)
            .background(Theme.pool, in: .rect(cornerRadius: Theme.Radius.control))
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(amount)")
        .accessibilityAddTraits(.isButton)
    }
}
