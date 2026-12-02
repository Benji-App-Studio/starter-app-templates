import SwiftUI

/// A year in pixels: twelve columns of days, each square the colour of that day's mood. Days still
/// to come are outlined, today is ringed in ink, and tapping a past square opens that day.
struct YearPixels: View {
    let year: Int
    let moods: [String: Mood]
    let today: String
    let onSelect: (String) -> Void

    @State private var width = PixelMetrics.defaultWidth

    var body: some View {
        let grid = PixelGrid(width: width)
        Canvas { context, _ in
            let label = Font.system(size: PixelMetrics.labelSize, weight: .medium)
            for (index, letter) in PixelMetrics.monthLetters.enumerated() {
                let rect = grid.rect(month: index + 1, day: 1)
                context.draw(Text(letter).font(label).foregroundStyle(Theme.muted), at: CGPoint(x: rect.midX, y: PixelMetrics.header / 2 - 1))
            }
            for day in PixelMetrics.dayLabels {
                let rect = grid.rect(month: 1, day: day)
                context.draw(
                    Text(String(day)).font(label).foregroundStyle(Theme.muted).monospacedDigit(),
                    at: CGPoint(x: PixelMetrics.rowLabels - PixelMetrics.gap * 2, y: rect.midY),
                    anchor: .trailing
                )
            }
            for month in 1...12 {
                for day in 1...DayKey.daysInMonth(year: year, month: month) {
                    let key = DayKey.key(year: year, month: month, day: day)
                    let rect = grid.rect(month: month, day: day)
                    let square = Path(roundedRect: rect, cornerRadius: grid.cell * PixelMetrics.cornerShare)
                    if let mood = moods[key] {
                        context.fill(square, with: .color(Theme.mood(mood)))
                    } else if key > today {
                        context.stroke(square.strokedPath(StrokeStyle(lineWidth: Theme.Size.hairline)), with: .color(Theme.hairline))
                    } else {
                        context.fill(square, with: .color(Theme.emptyDay))
                    }
                    if key == today {
                        let ring = Path(roundedRect: rect.insetBy(dx: -1, dy: -1), cornerRadius: grid.cell * PixelMetrics.cornerShare + 1)
                        context.stroke(ring, with: .color(Theme.ink), lineWidth: PixelMetrics.todayStroke)
                    }
                }
            }
        }
        .frame(height: grid.height)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .contentShape(.rect)
        .onTapGesture(coordinateSpace: .local) { location in
            if let day = grid.day(at: location, year: year), day <= today {
                onSelect(day)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Year \(String(year)) in pixels")
        .accessibilityValue(summary)
        .accessibilityHint("Each day is also listed below")
        .accessibilityAddTraits(.isImage)
        .accessibilityActions {
            if today.hasPrefix("\(year)-") {
                Button("Open today") { onSelect(today) }
            }
        }
    }

    /// What the grid shows, for VoiceOver: how many days, the most common mood, the count of each,
    /// and today's square when this is the current year.
    private var summary: String {
        guard !moods.isEmpty else { return "No days written yet" }
        let counts = Dictionary(grouping: moods.values, by: { $0 }).mapValues(\.count)
        let written = "\(moods.count) \(moods.count == 1 ? "day" : "days") written"
        let mostly = counts.max { $0.value != $1.value ? $0.value < $1.value : $0.key < $1.key }.map { "mostly \($0.key.label.lowercased())" }
        let each = Mood.allCases.reversed().compactMap { mood in
            counts[mood].map { "\($0) \(mood.label.lowercased())" }
        }
        var parts = [written]
        if let mostly { parts.append(mostly) }
        parts.append(each.formatted(.list(type: .and)))
        if today.hasPrefix("\(year)-") {
            parts.append(moods[today].map { "today is \($0.label.lowercased())" } ?? "today is not written yet")
        }
        return parts.joined(separator: ". ")
    }
}
