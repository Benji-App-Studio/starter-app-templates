import SwiftUI

/// What is free and what PRO adds, line by line.
struct ComparisonTable: View {
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Text("Free").frame(width: Theme.Size.primaryButton)
                Text("PRO").frame(width: Theme.Size.primaryButton)
            }
            .font(Theme.Typeface.label)
            .foregroundStyle(Theme.muted)
            .padding(.bottom, Theme.Spacing.xs)
            ForEach(PaywallConfig.comparison) { row in
                HStack {
                    Text(row.title)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    mark(row.isFree).frame(width: Theme.Size.primaryButton)
                    mark(true).frame(width: Theme.Size.primaryButton)
                }
                .frame(minHeight: Theme.Size.tapTarget)
                .overlay(alignment: .top) {
                    Rectangle().fill(Theme.hairline).frame(height: Theme.Stroke.hairline)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(row.title): \(row.isFree ? "free and PRO" : "PRO only")")
            }
        }
        .card(padding: Theme.Spacing.lg)
    }

    private func mark(_ included: Bool) -> some View {
        Image(systemName: included ? "checkmark.circle.fill" : "minus")
            .font(.body.weight(.semibold))
            .foregroundStyle(included ? Theme.forest : Theme.track)
    }
}
