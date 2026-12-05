import SwiftUI

/// The symptoms logged most often in the last 30 days.
struct SymptomStatsCard: View {
    let logs: [DayLog]

    private var counts: [(symptom: Symptom, days: Int)] {
        let since = DayKey.add(-29, to: .now)
        var tally: [String: Int] = [:]
        for log in logs where log.day >= since {
            for logged in log.symptoms {
                tally[logged.id, default: 0] += 1
            }
        }
        var items: [(symptom: Symptom, days: Int)] = []
        for (id, days) in tally {
            if let symptom = CycleConfig.symptom(id) {
                items.append((symptom, days))
            }
        }
        items.sort { lhs, rhs in
            lhs.days == rhs.days ? lhs.symptom.title < rhs.symptom.title : lhs.days > rhs.days
        }
        return Array(items.prefix(5))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Symptoms, last 30 days")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            if counts.isEmpty {
                Text("Symptoms you log will be counted here.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
            } else {
                let most = CGFloat(counts.first?.days ?? 1)
                ForEach(counts, id: \.symptom.id) { item in
                    AdaptiveRow {
                        HStack(spacing: Theme.Spacing.sm) {
                            Image(systemName: item.symptom.symbol)
                                .foregroundStyle(Theme.accent)
                                .frame(width: Theme.Size.icon)
                            Text(item.symptom.title)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                                .frame(minWidth: 96, alignment: .leading)
                        }
                        HStack(spacing: Theme.Spacing.sm) {
                            GeometryReader { proxy in
                                Capsule()
                                    .fill(Theme.accentSoft)
                                    .frame(width: max(proxy.size.width * CGFloat(item.days) / most, 8))
                            }
                            .frame(height: 8)
                            Text(item.days == 1 ? "1 day" : "\(item.days) days")
                                .font(Theme.Typeface.small.monospacedDigit())
                                .foregroundStyle(Theme.muted)
                                .fixedSize()
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(item.symptom.title), \(item.days == 1 ? "1 day" : "\(item.days) days")")
                }
            }
        }
        .card()
    }
}
