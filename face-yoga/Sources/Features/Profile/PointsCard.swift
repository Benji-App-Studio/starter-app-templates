import SwiftUI

/// "My Training Points": the total (opens the history) and the daily check-in.
struct PointsCard: View {
    let total: Int
    let checkedIn: Bool
    let onTotal: () -> Void
    let onCheckIn: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("My Training Points").font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: Theme.Spacing.sm)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
            layout {
                Button(action: onTotal) {
                    tile("Total Points") {
                        HStack(spacing: Theme.Spacing.xxs) {
                            Image(systemName: "star.circle.fill").foregroundStyle(Theme.gold)
                            Text("\(total)")
                                .font(Theme.Typeface.headline.monospacedDigit())
                                .foregroundStyle(Theme.gold)
                                .contentTransition(.numericText(value: Double(total)))
                            Image(systemName: "chevron.right").font(.caption2.weight(.bold)).foregroundStyle(Theme.muted)
                        }
                    }
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Total points: \(total)")
                .accessibilityHint("Shows how you earned them")
                Button(action: onCheckIn) {
                    tile("Daily Check-in") {
                        Label(checkedIn ? "Checked in" : "Check in here", systemImage: checkedIn ? "checkmark.circle.fill" : "hand.tap")
                            .font(Theme.Typeface.callout.weight(.medium))
                            .foregroundStyle(checkedIn ? Theme.sage : Theme.accent)
                            .contentTransition(.symbolEffect(.replace))
                    }
                }
                .buttonStyle(PressStyle())
                .allowsHitTesting(!checkedIn)
                .accessibilityValue(checkedIn ? "Done for today" : "")
            }
            .animation(Motion.quick, value: total)
            Text("Points mark your own consistency: a routine, a diary log, a photo or a check-in each earn some.")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    private func tile<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title).font(Theme.Typeface.callout).foregroundStyle(Theme.ink)
            content()
        }
        .padding(Theme.Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: Theme.Size.optionHeight, alignment: .leading)
        .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
        .contentShape(.rect(cornerRadius: Theme.Radius.small))
    }
}
