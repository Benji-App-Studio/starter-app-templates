import SwiftUI

/// A Settings row that does something: opens a sheet (chevron), leaves the app (arrow), or acts in
/// place (no glyph). An optional value sits before the glyph.
struct SettingsButtonRow: View {
    let symbol: String
    let title: String
    var subtitle: String?
    var value: String?
    var accessory: String? = "chevron.right"
    var isDestructive = false
    var showsDivider = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SettingsRowLayout(symbol: symbol, title: title, subtitle: subtitle, isDestructive: isDestructive, showsDivider: showsDivider, keepsTrailingInline: value == nil) {
                HStack(spacing: Theme.Spacing.xs) {
                    if let value {
                        Text(value)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(Theme.secondary)
                            .monospacedDigit()
                            .multilineTextAlignment(.trailing)
                            .lineLimit(2)
                    }
                    if let accessory {
                        Image(systemName: accessory)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Theme.secondary)
                            .accessibilityHidden(true)
                    }
                }
            }
        }
        .buttonStyle(PressStyle())
    }
}
