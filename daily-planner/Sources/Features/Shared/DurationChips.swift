import SwiftUI

/// 1, 15, 30, 45 minutes, 1 and 1.5 hours on a segmented track. A length set elsewhere ("More…")
/// shows as one more cell at the end.
struct DurationChips: View {
    @Binding var duration: Int
    var color: Color

    static let presets = [1, 15, 30, 45, 60, 90]

    var body: some View {
        let options = Self.presets.contains(duration) ? Self.presets : Self.presets + [duration]
        SegmentTrack(options: options, selection: $duration, color: color, fillsLeading: true,
                     title: { label($0, selected: $0 == duration) },
                     accessibilityTitle: { DurationText.long($0) })
    }

    /// The reference writes the unit only on the chosen cell: "1  15m  30  45  1h  1.5h".
    private func label(_ minutes: Int, selected: Bool) -> String {
        if minutes >= 60 { return DurationText.short(minutes) }
        return selected ? "\(minutes)m" : "\(minutes)"
    }
}
