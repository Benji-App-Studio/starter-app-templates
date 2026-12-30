import SwiftUI

/// One check-in of the six that open the insights: ticked or still to come.
struct StatsEntryDot: View {
    let isDone: Bool

    var body: some View {
        Image(systemName: isDone ? "checkmark" : "circle.dotted")
            .font(.footnote.weight(.bold))
            .foregroundStyle(isDone ? Theme.onSun : Theme.muted)
            .frame(width: Theme.Size.weekDot, height: Theme.Size.weekDot)
            .background(isDone ? Theme.sun : Theme.sunken, in: .circle)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
