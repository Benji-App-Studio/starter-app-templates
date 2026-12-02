import SwiftUI

/// The clock down the left of the night chart: "10 PM", "11 PM", each on its grid line.
struct HourAxis: View {
    let range: SkyRange
    let width: CGFloat

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(range.ticks, id: \.self) { hour in
                Text(Self.label(hour))
                    .font(Theme.Typeface.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: width, alignment: .trailing)
                    .position(x: width / 2, y: range.y(hour))
            }
        }
        .frame(width: width, height: range.height)
    }

    /// "10 PM", "12 AM", in the person's own clock style.
    private static func label(_ hour: Double) -> String {
        let midnight = Calendar.current.startOfDay(for: .now)
        return midnight.addingTimeInterval(hour * 3600).formatted(.dateTime.hour())
    }
}
