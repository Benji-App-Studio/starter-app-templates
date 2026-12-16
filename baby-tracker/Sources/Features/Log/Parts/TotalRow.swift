import SwiftUI

/// The right-aligned "Total 250 mL" line under the pump's side amounts.
struct TotalRow: View {
    let value: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            Spacer()
            Text("Total")
                .font(Theme.Typeface.rowLabel)
                .foregroundStyle(Theme.ink)
            Text(value ?? "0")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .frame(minHeight: Theme.Size.row)
        .accessibilityElement(children: .combine)
        .animation(Motion.quick, value: value)
    }
}
