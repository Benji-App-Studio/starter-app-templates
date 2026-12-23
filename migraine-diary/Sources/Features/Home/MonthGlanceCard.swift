import SwiftUI

/// This month in three numbers and the last fourteen days as dots coloured by pain.
struct MonthGlanceCard: View {
    let attacks: [Attack]
    @Environment(AppModel.self) private var model

    private let calendar = Calendar.current

    private var monthStats: DiaryStats {
        DiaryStats(attacks: attacks, from: calendar.dateInterval(of: .month, for: .now)?.start)
    }

    private var recentDays: [Date] {
        let today = calendar.startOfDay(for: .now)
        return (0..<14).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
    }

    var body: some View {
        let stats = monthStats
        let recentStats = DiaryStats(attacks: attacks, from: recentDays.first)
        let recent = recentStats.painByDay
        let recentAttackDays = recentStats.attackDays
        Button {
            model.tab = .records
        } label: {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack {
                    Text("This month")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(Theme.Typeface.caption.weight(.semibold))
                        .foregroundStyle(Theme.faint)
                }
                HStack(spacing: Theme.Spacing.md) {
                    number("\(stats.count)", stats.count == 1 ? "attack" : "attacks")
                    number("\(stats.attackDays.count)", "days with one")
                    number("\(stats.medicationDays.count)", "medication days")
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack(spacing: Theme.Spacing.xxs) {
                        ForEach(recentDays, id: \.self) { day in
                            Circle()
                                .fill(recent[day].map(Theme.pain)
                                      ?? (recentAttackDays.contains(day) ? Theme.painUnlogged : Theme.track))
                                .frame(maxWidth: .infinity)
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                    Text("Last 14 days")
                        .font(Theme.Typeface.small)
                        .foregroundStyle(Theme.faint)
                }
            }
            .card(padding: Theme.Spacing.lg)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("This month: \(stats.count) attacks, \(stats.attackDays.count) days with an attack, \(stats.medicationDays.count) medication days")
        .accessibilityHint("Opens Records")
    }

    private func number(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value)
                .font(Theme.Typeface.stat.monospacedDigit())
                .foregroundStyle(Theme.ink)
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
