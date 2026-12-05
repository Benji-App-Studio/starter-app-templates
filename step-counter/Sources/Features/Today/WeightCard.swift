import Charts
import SwiftUI

struct WeightCard: View {
    @Environment(Profile.self) private var profile
    /// Newest first.
    let entries: [WeightEntry]
    let log: () -> Void

    var body: some View {
        NavigationLink {
            WeightView()
        } label: {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack {
                    Label("Weight", systemImage: "scalemass")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                }
                if let latest = entries.first {
                    HStack(alignment: .bottom) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text("\(Formats.weight(latest.kilograms, units: profile.units)) \(profile.units.weightSymbol)")
                                .font(Theme.Typeface.number)
                                .monospacedDigit()
                                .foregroundStyle(Theme.ink)
                            Text(latest.date.formatted(.dateTime.day().month()))
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                        Spacer(minLength: Theme.Spacing.md)
                        Chart(entries.prefix(14).reversed()) { entry in
                            LineMark(x: .value("Date", entry.date), y: .value("Weight", entry.kilograms))
                                .foregroundStyle(Theme.Metric.weight)
                                .interpolationMethod(.catmullRom)
                        }
                        .chartXAxis(.hidden)
                        .chartYAxis(.hidden)
                        .chartYScale(domain: .automatic(includesZero: false))
                        .frame(width: Theme.Size.weightSparkline.width, height: Theme.Size.weightSparkline.height)
                        .accessibilityHidden(true)
                    }
                } else {
                    HStack {
                        Text("Log your weight to see the trend and your BMI.")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                        Spacer()
                        Button("Log", action: log)
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .frame(minWidth: Theme.Size.tap, minHeight: Theme.Size.tap)
                    }
                }
            }
            .card()
        }
        .buttonStyle(CardPressStyle())
    }
}
