import SwiftUI

/// A record row's trend: the top weight of the last few sessions as a thin steel line, with the
/// record's session dotted in record red when it is among them. One VoiceOver element with the first
/// and last weight.
struct TopSetSpark: View {
    /// Kilograms, oldest first.
    let values: [Double]
    /// The exercise's record weight in kilograms.
    let recordKg: Double
    let units: WeightUnit

    var body: some View {
        Canvas { context, size in
            guard let low = values.min(), let high = values.max() else { return }
            let inset = Theme.Size.sparkDot / 2
            let span = high - low
            let step = values.count > 1 ? (size.width - inset * 2) / Double(values.count - 1) : 0
            let points = values.enumerated().map { offset, value in
                CGPoint(
                    x: values.count > 1 ? inset + Double(offset) * step : size.width / 2,
                    y: span > 0 ? inset + (1 - (value - low) / span) * (size.height - inset * 2) : size.height / 2
                )
            }
            if points.count > 1 {
                var line = Path()
                line.addLines(points)
                context.stroke(line, with: .color(Theme.blockQuiet), style: StrokeStyle(lineWidth: Theme.Line.spark, lineCap: .round, lineJoin: .round))
            }
            if let best = values.lastIndex(of: recordKg) {
                let point = points[best]
                let dot = CGRect(x: point.x - inset, y: point.y - inset, width: Theme.Size.sparkDot, height: Theme.Size.sparkDot)
                context.fill(Path(ellipseIn: dot), with: .color(Theme.record))
            }
        }
        .frame(width: Theme.Size.sparkWidth, height: Theme.Size.sparkHeight)
        .accessibilityElement()
        .accessibilityLabel("Top set trend")
        .accessibilityValue(summary)
    }

    private var summary: String {
        guard let first = values.first, let last = values.last else { return "No weighted sessions" }
        return "From \(Formats.weight(first, units)) to \(Formats.weight(last, units)) over \(Formats.count(values.count, "session"))"
    }
}
