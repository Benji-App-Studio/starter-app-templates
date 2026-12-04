import SwiftUI

/// "Year in pixels": twelve columns of up to 31 days, each coloured by that day's average mood.
struct YearPixelsCard: View {
    let checkIns: [CheckIn]
    @State private var year = DayMath.calendar.component(.year, from: .now)

    var body: some View {
        let averages = averages
        let calendar = DayMath.calendar
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Year in pixels") {
                HStack(spacing: Theme.Spacing.xxs) {
                    Button("Previous year", systemImage: "chevron.left") { year -= 1 }
                        .labelStyle(.iconOnly)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    Text(String(year))
                        .font(Theme.Typeface.label)
                        .monospacedDigit()
                    Button("Next year", systemImage: "chevron.right") { year += 1 }
                        .labelStyle(.iconOnly)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .disabled(year >= calendar.component(.year, from: .now))
                }
                .foregroundStyle(Theme.ink)
            }
            Text("Your mood throughout a year")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            HStack(alignment: .top, spacing: 3) {
                ForEach(1...12, id: \.self) { month in
                    VStack(spacing: 3) {
                        Text(calendar.veryShortMonthSymbols[month - 1])
                            .font(Theme.Typeface.tiny)
                            .foregroundStyle(Theme.secondary)
                        ForEach(1...31, id: \.self) { day in
                            let date = calendar.date(from: DateComponents(year: year, month: month, day: day))
                            let valid = date.map { calendar.component(.month, from: $0) == month } ?? false
                            RoundedRectangle(cornerRadius: 2)
                                .fill(color(valid ? date.flatMap { averages[DayMath.start($0)] } : nil, valid: valid))
                                .frame(height: Theme.Size.pixel)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Year in pixels for \(String(year)), \(averages.count) days with check-ins")
        }
        .card()
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private var averages: [Date: Double] {
        let inYear = checkIns.filter { DayMath.calendar.component(.year, from: $0.date) == year }
        return Dictionary(grouping: inYear) { DayMath.start($0.date) }
            .mapValues { Double($0.map(\.mood).reduce(0, +)) / Double($0.count) }
    }

    private func color(_ average: Double?, valid: Bool) -> Color {
        guard valid else { return .clear }
        guard let average else { return Theme.fill }
        return Mood(clamping: Int(average.rounded())).color
    }
}
