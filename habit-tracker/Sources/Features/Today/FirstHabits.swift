import SwiftUI

/// Today with no habits: the board is still there, as empty sockets. The four starters for the
/// chosen focus sit in the sockets, one tap each, and a wide socket below writes your own.
struct FirstHabits: View {
    let starters: [Starter]
    let onAdd: (Starter) -> Void
    let onCreate: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm, alignment: .top),
            count: dynamicTypeSize.isAccessibilitySize ? 1 : 2
        )
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Fill your board")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("Tap a socket to add the habit. Each one repeats every day.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                ForEach(starters, id: \.self) { starter in
                    AddSocket(title: starter.name, symbol: starter.symbol, isTile: true) { onAdd(starter) }
                        .accessibilityLabel("Add \(starter.name)")
                }
            }
            AddSocket(title: "Write my own", detail: "Any name, any days", symbol: "pencil", action: onCreate)
        }
    }
}
