import SwiftUI

/// Next period, next fertile window and ovulation.
struct NextDatesCard: View {
    let math: CycleMath

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Coming up")
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            if let next = math.nextStart {
                row("drop.fill", Theme.Phase.period, "Next period", next.formatted(.dateTime.month(.abbreviated).day()))
            }
            if let window = math.nextFertileWindow {
                row("leaf.fill", Theme.Phase.fertile, "Fertile window",
                    "\(window.lowerBound.formatted(.dateTime.month(.abbreviated).day())) – \(window.upperBound.formatted(.dateTime.month(.abbreviated).day()))")
            }
            if let ovulation = math.nextOvulation {
                row("sparkle", Theme.Phase.ovulation, "Ovulation", ovulation.formatted(.dateTime.month(.abbreviated).day()))
            }
        }
        .card()
    }

    private func row(_ symbol: String, _ color: Color, _ title: String, _ value: String) -> some View {
        AdaptiveRow(spacing: Theme.Spacing.xxs) {
            HStack {
                Image(systemName: symbol)
                    .foregroundStyle(color)
                    .frame(width: Theme.Size.icon)
                Text(title).foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
            Text(value).foregroundStyle(Theme.ink).fontWeight(.semibold)
        }
        .font(Theme.Typeface.callout)
        .accessibilityElement(children: .combine)
    }
}
