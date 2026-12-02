import SwiftUI

struct CravingRow: View {
    let craving: Craving
    let isFirst: Bool

    var body: some View {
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
        .padding(.vertical, Theme.Spacing.sm)
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.hairline).frame(height: isFirst ? 0 : Theme.Stroke.hairline)
        }
        .accessibilityElement(children: .combine)
    }
}
