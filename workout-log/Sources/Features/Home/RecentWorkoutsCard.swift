import SwiftUI

/// "Last 14 workouts" on Home: volume with a bar per session (newest on the right) and whether it is
/// climbing, then three tiles for time trained, records and sets.
struct RecentWorkoutsCard: View {
    /// Finished workouts, oldest first, already cut to the last few.
    let workouts: [Workout]
    let units: WeightUnit

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            volumeCard
            HStack(spacing: Theme.Spacing.xs) {
                tile("Time", Formats.duration(workouts.reduce(0) { $0 + $1.duration }))
                tile("Records", "\(workouts.reduce(0) { $0 + $1.recordCount })")
                tile("Sets", "\(workouts.reduce(0) { $0 + $1.completedSets.count })")
            }
        }
    }

    private var volumes: [Double] { workouts.map(\.volumeKg) }

    private var volumeCard: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text("Volume")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                Text("\(Formats.volume(volumes.reduce(0, +), units)) \(units.rawValue)")
                    .font(Theme.Typeface.numeralSmall)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.number)
                Label(trendTitle, systemImage: trendSymbol)
                    .labelStyle(TrailingIconLabelStyle())
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.carbs)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            SparkBars(shares: shares)
        }
        .padding(Theme.Spacing.md)
        .cardBackground()
        .accessibilityElement(children: .combine)
    }

    /// One share per slot, 0 for empty slots on the left, so the newest session is always on the right.
    private var shares: [Double] {
        let peak = max(volumes.max() ?? 0, 1)
        let empty = Array(repeating: 0.0, count: max(Theme.Size.recentWorkouts - volumes.count, 0))
        return empty + volumes.map { $0 / peak }
    }

    private func tile(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text(title)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            Text(value)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(Theme.Fit.number)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.sm)
        .cardBackground()
        .accessibilityElement(children: .combine)
    }

    /// Compares the newer half of the sessions with the older half.
    private func trend(_ volumes: [Double]) -> Double {
        guard volumes.count >= 2 else { return 0 }
        let half = volumes.count / 2
        let older = volumes.prefix(half).reduce(0, +) / Double(half)
        let newer = volumes.suffix(half).reduce(0, +) / Double(half)
        return newer - older
    }

    private var trendTitle: String {
        let change = trend(volumes)
        if volumes.count < 2 { return "Keep logging" }
        return change > 0 ? "Progressive overload" : change < 0 ? "Lighter lately" : "Holding steady"
    }

    private var trendSymbol: String {
        let change = trend(volumes)
        return change > 0 ? "arrow.up.right.circle.fill" : change < 0 ? "arrow.down.right.circle.fill" : "equal.circle.fill"
    }
}

/// Thin bars, one per session; the newest is in colour.
struct SparkBars: View {
    let shares: [Double]

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.xxs) {
            ForEach(shares.indices, id: \.self) { slot in
                bar(share: shares[slot], isNewest: slot == shares.count - 1 && shares[slot] > 0)
            }
        }
        .accessibilityHidden(true)
    }

    private func bar(share: Double, isNewest: Bool) -> some View {
        Capsule()
            .fill(isNewest ? Theme.carbs : Theme.blockQuiet)
            .frame(width: Theme.Size.sparkBar, height: max(Theme.Size.sparkBar, Theme.Size.homeSparkHeight * CGFloat(share)))
            .frame(height: Theme.Size.homeSparkHeight, alignment: .bottom)
            .background(Theme.raised, in: .capsule)
    }
}
