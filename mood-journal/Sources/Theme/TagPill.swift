import SwiftUI

/// A small read-only label: test tags, minutes and question counts.
struct TagPill: View {
    let text: String
    var symbol: String?

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            if let symbol {
                Image(systemName: symbol).imageScale(.small)
            }
            Text(text)
        }
        .font(Theme.Typeface.tiny)
        .foregroundStyle(Theme.secondary)
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.vertical, Theme.Spacing.xxs)
        .background(Theme.fill, in: .capsule)
    }
}
