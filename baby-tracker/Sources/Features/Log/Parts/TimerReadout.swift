import SwiftUI

/// The big thin serif clock on timer sheets: "9 M 20 S", "1 H 17 M". Seconds appear once there are any,
/// or while the timer runs; hours only where a timer can run that long (sleep, pumping).
struct TimerReadout: View {
    let seconds: Int
    var showsHours = false
    var isRunning = false

    private var parts: [(value: String, unit: String)] {
        let h = seconds / 3600
        let m = showsHours ? (seconds % 3600) / 60 : seconds / 60
        let s = seconds % 60
        var result: [(String, String)] = []
        if showsHours { result.append(("\(h)", "H")) }
        let padsMinutes = showsHours && h > 0
        result.append((padsMinutes ? String(format: "%02d", m) : "\(m)", "M"))
        if isRunning || s > 0 {
            result.append((seconds >= 60 ? String(format: "%02d", s) : "\(s)", "S"))
        }
        return result
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            ForEach(parts, id: \.unit) { part in
                Text(part.value)
                    .font(Theme.Typeface.timer)
                    .contentTransition(.numericText())
                Text(part.unit)
                    .font(.system(.caption2, design: .serif))
                    .padding(.leading, 1)
                    .padding(.trailing, part.unit == parts.last?.unit ? 0 : Theme.Spacing.xs)
            }
        }
        .foregroundStyle(Theme.ink)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .animation(Motion.quick, value: seconds)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Format.duration(TimeInterval(seconds)))
    }
}
