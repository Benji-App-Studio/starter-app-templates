import SwiftUI

/// A month at a glance: small dots for each day, coloured like the big calendar.
struct MiniMonth: View {
    let month: Date
    let math: CycleMath
    let logs: [Date: DayLog]
    let showsFertility: Bool

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(month.formatted(.dateTime.month(.wide)))
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(DayKey.monthStart(.now) == month ? Theme.accent : Theme.ink)
            LazyVGrid(columns: columns, spacing: 2) {
                ForEach(Array(sixWeeks.enumerated()), id: \.offset) { _, day in
                    if let day {
                        dot(for: day)
                    } else {
                        Color.clear.frame(height: Theme.Size.miniCell)
                    }
                }
            }
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
    }

    /// The month's days padded to six full weeks, so every mini month is the same height.
    private var sixWeeks: [Date?] {
        let days = DayKey.grid(for: month)
        return days + Array(repeating: nil, count: max(0, 42 - days.count))
    }

    private func dot(for day: Date) -> some View {
        let info = math.info(for: day, loggedPeriod: logs[day]?.isPeriod ?? false)
        let color: Color = if info.isLoggedPeriod {
            Theme.Phase.period
        } else if info.isPredictedPeriod {
            Theme.Phase.period.opacity(0.4)
        } else if showsFertility && info.isOvulation {
            Theme.Phase.ovulation
        } else if showsFertility && info.isFertile {
            Theme.Phase.fertile.opacity(0.5)
        } else {
            Theme.track
        }
        return Circle()
            .fill(color)
            .frame(width: Theme.Size.miniCell, height: Theme.Size.miniCell)
            .overlay {
                if DayKey.isSameDay(day, .now) {
                    Circle().strokeBorder(Theme.ink, lineWidth: 1.5)
                }
            }
    }
}
