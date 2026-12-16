import SwiftUI

/// One kind in the Summary sheet: art, serif name with a tinted count, and its totals one per line.
struct SummaryRow: View {
    let kind: LogKind
    let count: Int
    let lines: [String]

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            ArtIcon(name: kind.icon, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: Theme.Spacing.xs) {
                    Text(kind.title)
                        .font(Theme.Typeface.rowLabel)
                        .foregroundStyle(Theme.ink)
                    Text("\(count)")
                        .font(Theme.Typeface.micro.weight(.semibold).monospacedDigit())
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 1)
                        .background(kind.tint, in: .rect(cornerRadius: 4))
                }
                ForEach(lines, id: \.self) { line in
                    Text(line)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.row + 14)
        .accessibilityElement(children: .combine)
    }
}
