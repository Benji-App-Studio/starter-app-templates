import SwiftUI

struct LegendDot: View {
    let color: Color
    let title: String

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(title).font(Theme.Typeface.caption).foregroundStyle(Theme.ink)
        }
    }
}
