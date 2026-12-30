import SwiftUI

/// How often each emotion was the main one, the most frequent on top.
struct EmotionHistory: View {
    let checkIns: [CheckIn]

    /// `emotion` is nil for "I'm feeling indifferent today".
    private struct Row: Identifiable {
        let emotion: CheckInEmotion?
        let count: Int
        var id: String { emotion?.id ?? "indifferent" }
    }

    var body: some View {
        let rows = rows
        let most = rows.first?.count ?? 1
        VStack(spacing: Theme.Spacing.md) {
            ForEach(rows) { row in
                HStack(spacing: Theme.Spacing.sm) {
                    if let emotion = row.emotion {
                        emotion.art.image
                            .resizable()
                            .scaledToFit()
                            .frame(width: Theme.Size.goalIcon, height: Theme.Size.goalIcon)
                            .accessibilityHidden(true)
                    } else {
                        IconWell(symbol: "minus", tint: Theme.muted)
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(row.emotion?.title ?? "Indifferent")
                                .foregroundStyle(Theme.ink)
                            Spacer(minLength: Theme.Spacing.xs)
                            Text(row.count, format: .number)
                                .foregroundStyle(Theme.secondary)
                                .monospacedDigit()
                                .contentTransition(.numericText())
                        }
                        .font(Theme.Typeface.labelStrong)
                        ProgressBar(value: Double(row.count) / Double(most), tint: row.emotion?.tint ?? Theme.muted, height: Theme.Size.historyBar)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(row.emotion?.title ?? "Indifferent")
                .accessibilityValue(row.count == 1 ? "1 day" : "\(row.count) days")
            }
        }
        .card()
    }

    private var rows: [Row] {
        (CheckInEmotion.allCases.map(Optional.some) + [nil])
            .map { emotion in Row(emotion: emotion, count: checkIns.count { $0.emotionValue == emotion }) }
            .filter { $0.count > 0 }
            .sorted { $0.count > $1.count }
    }
}
