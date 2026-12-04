import SwiftUI

/// "Joy/Down": for good days or bad days, the activities that appear on them and how often.
struct JoyDownCard: View {
    let checkIns: [CheckIn]
    @Binding var showsJoy: Bool

    var body: some View {
        let rows = rows
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Joy/Down")
            Text("Activities that influenced your mood")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
            Picker("Joy or down", selection: $showsJoy) {
                Text("Joy").tag(true)
                Text("Down").tag(false)
            }
            .pickerStyle(.segmented)
            if rows.isEmpty {
                Text("No activities added for this period")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: 80)
            }
            ForEach(rows, id: \.activity.id) { row in
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: row.activity.symbol)
                        .foregroundStyle(Theme.Tint.skyInk)
                        .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                        .background(Theme.Tint.sky, in: .circle)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack {
                            Text(row.activity.title)
                                .font(Theme.Typeface.subheadline)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Text(row.share, format: .percent.precision(.fractionLength(0)))
                                .font(Theme.Typeface.captionBold)
                                .foregroundStyle(Theme.secondary)
                        }
                        GeometryReader { proxy in
                            Capsule().fill(Theme.fill)
                                .overlay(alignment: .leading) {
                                    Capsule()
                                        .fill(showsJoy ? Theme.success : Theme.plum)
                                        .frame(width: proxy.size.width * row.share)
                                }
                        }
                        .frame(height: Theme.Size.progress)
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
        .card()
        .animation(Motion.fill, value: showsJoy)
    }

    /// Share of joy (or down) check-ins that include each activity, top five.
    private var rows: [(activity: Activity, share: Double)] {
        let pool = checkIns.filter { showsJoy ? $0.moodValue.isJoy : $0.moodValue.isDown }
        guard !pool.isEmpty else { return [] }
        let counts = Dictionary(pool.flatMap(\.activities).map { ($0, 1) }, uniquingKeysWith: +)
        return counts
            .compactMap { id, count in Activity.named(id).map { (activity: $0, share: Double(count) / Double(pool.count)) } }
            .sorted { $0.share > $1.share }
            .prefix(5)
            .map { $0 }
    }
}
