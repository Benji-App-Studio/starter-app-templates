import SwiftUI

/// One row of the board: a symbol column, then last week and this week as two groups of seven
/// equal cells with a wider gap between them. Cells shrink on narrow phones and stop growing at
/// the board's peg size.
struct PegboardRow<Cell: View, Symbol: View>: View {
    let days: [Date]
    @ViewBuilder let cell: (Date) -> Cell
    @ViewBuilder let symbol: () -> Symbol

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            symbol()
                .frame(width: Theme.Size.boardSymbol, height: Theme.Size.boardSymbol)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach([Array(days.prefix(7)), Array(days.dropFirst(7))], id: \.self) { week in
                    HStack(spacing: Theme.Spacing.xxs) {
                        ForEach(week, id: \.self) { date in
                            cell(date)
                                .frame(maxWidth: Theme.Size.boardPeg, maxHeight: Theme.Size.boardPeg)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
        }
    }
}
