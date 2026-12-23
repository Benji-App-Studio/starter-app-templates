import SwiftUI

/// A card's big serif statement: "right" with "last side" under it, or "120" with a small "mL".
struct StatementText: View {
    let statement: CardStatement
    var alignment: HorizontalAlignment = .center

    var body: some View {
        VStack(alignment: alignment, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(statement.value)
                    .font(Theme.Typeface.statement)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText())
                if let unit = statement.unit {
                    Text(unit)
                        .font(.system(.footnote, design: .serif))
                }
            }
            if let caption = statement.caption {
                Text(caption)
                    .font(.system(.subheadline, design: .serif))
                    .foregroundStyle(Theme.secondary)
            }
        }
        .foregroundStyle(Theme.ink)
    }
}
