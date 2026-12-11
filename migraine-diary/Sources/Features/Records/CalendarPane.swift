import SwiftUI

/// A month of days coloured by the highest pain recorded, with the chosen day's records below.
struct CalendarPane: View {
    let attacks: [Attack]

    @Environment(AppModel.self) private var model
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now
    @State private var selectedDay: Date?

    private let calendar = Calendar.current

    private var monthStats: DiaryStats {
        DiaryStats(attacks: attacks, from: calendar.date(byAdding: .day, value: -7, to: month), to: monthEnd)
    }

    private var monthEnd: Date {
        calendar.date(byAdding: DateComponents(month: 1, second: -1), to: month) ?? month
    }

    private var dayAttacks: [Attack] {
        guard let selectedDay else { return [] }
        let next = calendar.date(byAdding: .day, value: 1, to: selectedDay) ?? selectedDay
        return attacks.filter { $0.start < next && ($0.end ?? .now) >= selectedDay }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack {
                    Text(month, format: .dateTime.month(.wide).year())
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.opacity)
                    Spacer()
                    monthButton("chevron.left", -1, "Previous month")
                    monthButton("chevron.right", 1, "Next month")
                        .disabled(calendar.isDate(month, equalTo: .now, toGranularity: .month))
                }
                let stats = monthStats
                PainCalendar(month: month, painByDay: stats.painByDay, attackDays: stats.attackDays,
                             selectedDay: $selectedDay)
                PainLegend()
            }
            .card(padding: Theme.Spacing.lg)
            if let selectedDay {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text(selectedDay, format: .dateTime.weekday(.wide).day().month(.wide))
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    if dayAttacks.isEmpty {
                        Text("Nothing recorded on this day.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                        Button("Log an attack for this day") {
                            let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: selectedDay)
                            model.startLog(LogRequest(start: noon))
                        }
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .frame(minHeight: Theme.Size.tapTarget)
                    } else {
                        ForEach(dayAttacks) { attack in
                            AttackRow(attack: attack)
                        }
                    }
                }
                .transition(.opacity)
            }
        }
        .motion(Motion.quick, value: selectedDay)
        .motion(Motion.screen, value: month)
        .sensoryFeedback(.selection, trigger: selectedDay)
        .sensoryFeedback(.selection, trigger: month)
    }

    private func monthButton(_ symbol: String, _ change: Int, _ label: String) -> some View {
        Button {
            month = calendar.date(byAdding: .month, value: change, to: month) ?? month
            selectedDay = nil
        } label: {
            Image(systemName: symbol)
                .font(Theme.Typeface.headline)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
