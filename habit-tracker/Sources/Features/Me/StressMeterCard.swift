import SwiftUI

/// A gentle stress read-out from the last seven days of moods: a character, a four-colour bar and a
/// marker. It is a mood summary, not a medical measure.
struct StressMeterCard: View {
    let moods: [MoodEntry]
    /// 0 to 1 as the marker glides from the left to its level on the first visit.
    var settled = 1.0

    private var level: Double? {
        let recent = moods.filter { DayMath.daysBetween($0.date, .now) < 7 }
        guard !recent.isEmpty else { return nil }
        return recent.map(\.mood.strain).reduce(0, +) / Double(recent.count)
    }

    private var label: String {
        guard let level else { return "No data" }
        switch level {
        case ..<0.25: return "Relaxed"
        case ..<0.5: return "Balanced"
        case ..<0.75: return "Tense"
        default: return "Stressed"
        }
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(level.map { $0 < 0.5 ? "dot-heart" : "dot-sad" } ?? "dot-think")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.avatar, height: Theme.Size.avatar)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Stress Meter").font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
                Text(level == nil ? "Log a few moods to see this." : label)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                GeometryReader { proxy in
                    HStack(spacing: 2) {
                        ForEach([HabitColor.mint, .sky, .butter, .coral], id: \.self) { color in
                            Capsule().fill(color.solid)
                        }
                    }
                    .overlay(alignment: .leading) {
                        if let level {
                            Circle()
                                .fill(Theme.surface)
                                .stroke(Theme.ink, lineWidth: Theme.Line.selection)
                                .frame(width: Theme.Spacing.md, height: Theme.Spacing.md)
                                .offset(x: (proxy.size.width - Theme.Spacing.md) * level * settled)
                        }
                    }
                }
                .frame(height: Theme.Size.progressBar)
            }
        }
        .card()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Stress meter")
        .accessibilityValue(label)
    }
}
