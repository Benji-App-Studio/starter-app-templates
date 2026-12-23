import SwiftUI

/// Free against Premium, row by row.
struct ComparisonTable: View {
    private let rows: [(String, Bool)] = [
        ("Daily Kegel session", true),
        ("Guide, muscle check and quiz", true),
        ("Sessions 2 and 3 every day", false),
        ("5 core exercises", false),
        ("Diaphragmatic breathing", false),
        ("Every article in Learn", false),
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(AppConfig.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("Free")
                    .frame(width: Theme.Size.thumb)
                HStack(spacing: Theme.Spacing.xxs) {
                    Image(systemName: "crown.fill")
                        .accessibilityHidden(true)
                    Text("Premium")
                }
                .foregroundStyle(Theme.gold)
                    .frame(width: Theme.Size.thumb + Theme.Spacing.md)
            }
            .font(Theme.Typeface.caption.weight(.semibold))
            .foregroundStyle(Theme.muted)
            .padding(.bottom, Theme.Spacing.sm)
            ForEach(rows, id: \.0) { row in
                Divider().overlay(Theme.hairline)
                HStack {
                    Text(row.0)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    mark(row.1)
                        .frame(width: Theme.Size.thumb)
                    mark(true)
                        .frame(width: Theme.Size.thumb + Theme.Spacing.md)
                }
                .padding(.vertical, Theme.Spacing.sm)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(row.0): \(row.1 ? "free and premium" : "premium only")")
            }
        }
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .card(padding: Theme.Spacing.lg)
    }

    private func mark(_ included: Bool) -> some View {
        Image(systemName: included ? "checkmark.circle.fill" : "minus")
            .foregroundStyle(included ? Theme.positive : Theme.faint)
            .accessibilityHidden(true)
    }
}
