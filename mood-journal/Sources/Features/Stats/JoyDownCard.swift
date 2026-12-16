import SwiftUI

/// "Joy/Down": for good days or bad days, the activities that appear on them and how often.
struct JoyDownCard: View {
    let checkIns: [CheckIn]
    @Binding var showsJoy: Bool

    var body: some View {
        let rows = rows
        let color = showsJoy ? Theme.Tint.skyInk : Theme.flame
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Joy/Down", color: color)
            Text("Activities that influenced your mood")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.ink.opacity(0.8))
            SegmentToggle(options: [(value: true, title: "Joy"), (value: false, title: "Down")], selection: $showsJoy)
            if rows.isEmpty {
                VStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: "cloud.sun.fill")
                        .symbolRenderingMode(.multicolor)
                        .font(.title3)
                    Text("No activities added for this period")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, minHeight: Theme.Size.joyDownList)
            }
            ForEach(rows, id: \.activity.id) { row in
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Label(row.activity.title.lowercased(), systemImage: row.activity.symbol)
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.ink)
                    GeometryReader { proxy in
                        RoundedRectangle(cornerRadius: Theme.Radius.small / 2)
                            .fill(LinearGradient(colors: [color, color.opacity(0.45)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(Theme.Size.joyDownMin, proxy.size.width * row.share))
                            .overlay(alignment: .leading) {
                                Text(row.share, format: .percent.precision(.fractionLength(0)))
                                    .font(Theme.Typeface.captionBold)
                                    .foregroundStyle(Theme.onAccent)
                                    .padding(.leading, Theme.Spacing.xs)
                            }
                    }
                    .frame(height: Theme.Size.joyDownBar)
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
