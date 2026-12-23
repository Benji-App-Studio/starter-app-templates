import SwiftUI

/// Totals for a range, as four tiles: workouts, active minutes, active days and estimated energy.
struct Totals: View {
    let sessions: [WorkoutSession]
    @State private var range: StatsRange = .all
    @Environment(\.dynamicTypeSize) private var typeSize

    enum StatsRange: String, CaseIterable, Identifiable {
        case all = "All time"
        case month = "30 days"
        case week = "7 days"
        var id: String { rawValue }

        var days: Int? {
            switch self {
            case .all: nil
            case .month: 30
            case .week: 7
            }
        }
    }

    private var inRange: [WorkoutSession] {
        guard let days = range.days,
              let start = Calendar.current.date(byAdding: .day, value: -(days - 1), to: Calendar.current.startOfDay(for: .now))
        else { return sessions }
        return sessions.filter { $0.startedAt >= start }
    }

    var body: some View {
        let picked = inRange
        let seconds = picked.reduce(0) { $0 + $1.seconds }
        let minutes = Int((Double(seconds) / 60).rounded())
        let calories = picked.reduce(0) { $0 + $1.calories }
        let activeDays = Set(picked.map { Calendar.current.startOfDay(for: $0.startedAt) }).count
        VStack(spacing: Theme.Spacing.md) {
            Picker("Range", selection: $range) {
                ForEach(StatsRange.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            let tiles = [
                ("badge-medal", "\(picked.count)", picked.count == 1 ? "Workout" : "Workouts"),
                ("badge-stopwatch", "\(minutes)", minutes == 1 ? "Minute" : "Minutes"),
                ("badge-calendar", "\(activeDays)", activeDays == 1 ? "Active day" : "Active days"),
                ("badge-streak", "\(calories)", "Calories, about"),
            ]
            Group {
                if typeSize.isAccessibilitySize {
                    VStack(spacing: Theme.Spacing.sm) {
                        ForEach(tiles, id: \.0) { tile($0.0, $0.1, $0.2) }
                    }
                } else {
                    Grid(horizontalSpacing: Theme.Spacing.sm, verticalSpacing: Theme.Spacing.sm) {
                        GridRow {
                            tile(tiles[0].0, tiles[0].1, tiles[0].2)
                            tile(tiles[1].0, tiles[1].1, tiles[1].2)
                        }
                        GridRow {
                            tile(tiles[2].0, tiles[2].1, tiles[2].2)
                            tile(tiles[3].0, tiles[3].1, tiles[3].2)
                        }
                    }
                }
            }
            .animation(Motion.value, value: range)
        }
        .sensoryFeedback(.selection, trigger: range)
    }

    private func tile(_ badge: String, _ value: String, _ label: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(decorative: badge)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(Theme.Typeface.stat)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                Text(label)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline)
        }
        .accessibilityElement(children: .combine)
    }
}
