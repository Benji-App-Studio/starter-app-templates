import SwiftUI

/// Two columns side by side. The right one is the plan and carries the accent.
struct CompareCards: View {
    struct Column {
        let title: String
        let lines: [String]
        let symbol: String
    }

    let left: Column
    let right: Column
    var highlightsBoth = false

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            column(left, highlighted: highlightsBoth)
            column(right, highlighted: true)
        }
    }

    private func column(_ column: Column, highlighted: Bool) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(column.title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(highlighted ? Theme.accent : Theme.muted)
            ForEach(column.lines, id: \.self) { line in
                HStack(alignment: .top, spacing: Theme.Spacing.xs) {
                    Image(systemName: column.symbol)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(highlighted ? Theme.success : Theme.danger)
                        .frame(width: Theme.Size.check, height: Theme.Size.check)
                        .background((highlighted ? Theme.successSoft : Theme.well), in: .circle)
                    Text(line)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(Theme.Spacing.md)
        .background(highlighted ? Theme.surface : Theme.well, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .strokeBorder(highlighted && !highlightsBoth ? Theme.accent : .clear, lineWidth: Theme.Stroke.selected)
        }
        .accessibilityElement(children: .combine)
    }
}
