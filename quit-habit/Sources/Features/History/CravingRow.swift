import SwiftUI

/// One craving: the symbol of what set it off, its name and time, and the breathing it took.
struct CravingRow: View {
    let craving: Craving
    let isFirst: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
            Image(systemName: CravingTrigger.symbol(for: craving.trigger) ?? "wind")
                .font(.callout)
                .foregroundStyle(Theme.secondary)
                .frame(width: Theme.Size.symbol)
                .accessibilityHidden(true)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    CravingRowTitle(craving: craving)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    CravingRowBreathing(seconds: craving.breathingSeconds)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    CravingRowTitle(craving: craving)
                    CravingRowBreathing(seconds: craving.breathingSeconds)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.hairline).frame(height: isFirst ? 0 : Theme.Stroke.hairline)
        }
        .accessibilityElement(children: .combine)
    }
}
