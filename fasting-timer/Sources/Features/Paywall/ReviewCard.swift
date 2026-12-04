import SwiftUI

struct ReviewCard: View {
    let name: String
    let text: String

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(spacing: 2) {
                ForEach(0..<5, id: \.self) { _ in Image(systemName: "star.fill") }
            }
            .font(.caption)
            .foregroundStyle(Theme.star)
            .accessibilityLabel("Five stars")
            Text(text).font(Theme.Typeface.callout).foregroundStyle(Theme.ink)
            Text(name).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}
