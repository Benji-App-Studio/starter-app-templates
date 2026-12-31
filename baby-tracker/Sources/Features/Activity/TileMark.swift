import SwiftUI

/// The round sign in a tile's corner: plus, lock, or stop.
struct TileMark: View {
    let isRunning: Bool
    var isLocked = false

    var body: some View {
        Image(systemName: isRunning ? "stop.fill" : isLocked ? "lock.fill" : "plus")
            .font(.system(size: isRunning || isLocked ? 13 : 17, weight: .semibold))
            .foregroundStyle(isRunning ? Theme.onApricot : Theme.onAccent)
            .contentTransition(.symbolEffect(.replace))
            .frame(width: Theme.Size.tileMark, height: Theme.Size.tileMark)
            .background(isRunning ? Theme.apricot : Theme.accent, in: .circle)
            .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
            .contentShape(.circle)
    }
}
