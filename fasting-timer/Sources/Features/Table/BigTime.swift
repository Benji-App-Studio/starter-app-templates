import SwiftUI

/// "12 h 46 min": light figures with small units. The figures roll when they change.
struct BigTime: View {
    let interval: TimeInterval

    var body: some View {
        let (hours, minutes) = FastFormat.parts(interval)
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            if hours > 0 {
                Text("\(hours)").font(Theme.Typeface.time)
                Text("h").font(Theme.Typeface.timeUnit).padding(.trailing, 6)
            }
            if minutes > 0 || hours == 0 {
                Text("\(minutes)").font(Theme.Typeface.time)
                Text("min").font(Theme.Typeface.timeUnit)
            }
        }
        .contentTransition(.numericText(value: interval))
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FastFormat.spoken(interval))
    }
}
