import SwiftUI

/// How many quotes, thoughts and words have been saved across every book.
struct NotesTotals: View {
    let books: [Book]

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ForEach(NoteKind.allCases) { kind in
                VStack(spacing: Theme.Spacing.xxs) {
                    Image(systemName: kind.symbol)
                        .foregroundStyle(Theme.accent)
                        .frame(height: Theme.Size.icon)
                    Text("\(books.reduce(0) { $0 + $1.notes(of: kind).count })")
                        .font(Theme.Typeface.stat)
                        .monospacedDigit()
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    Text(kind.plural)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                .accessibilityElement(children: .combine)
            }
        }
    }
}
