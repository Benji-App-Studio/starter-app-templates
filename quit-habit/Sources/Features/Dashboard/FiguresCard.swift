import SwiftUI

/// Money, cigarettes and time as three equal columns on one card. Each opens its page.
struct FiguresCard: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    let math: QuitMath

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(title: "What I win back")
            Group {
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) { figures(isWide: true) }
                } else {
                    HStack(alignment: .top, spacing: 0) { figures(isWide: false) }
                }
            }
            .card(padding: Theme.Spacing.sm)
            if !math.hasQuit {
                Text("These start counting on your quit day.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
        }
    }

    @ViewBuilder private func figures(isWide: Bool) -> some View {
        figure(.money, art: .valueCoins, value: Currency.format(math.moneySaved, code: model.profile.currencyCode))
        if !isWide { divider }
        figure(.units, art: .valueNosmoke, value: math.unitsAvoided.formatted(.number.precision(.fractionLength(0)).rounded(rule: .down)))
        if !isWide { divider }
        figure(.time, art: .valueHourglass, value: Goal.duration(days: math.minutesSaved / 1_440))
    }

    private var divider: some View {
        Theme.hairline
            .frame(width: Theme.Stroke.hairline)
            .padding(.vertical, Theme.Spacing.xs)
    }

    private func figure(_ metric: Metric, art: Art, value: String) -> some View {
        NavigationLink(value: DashboardRoute.metric(metric)) {
            VStack(spacing: Theme.Spacing.xs) {
                art.image
                    .resizable()
                    .scaledToFit()
                    .frame(height: Theme.Size.figureArt)
                    .accessibilityHidden(true)
                VStack(spacing: 0) {
                    Text(value)
                        .font(Theme.Typeface.figure)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Scale.figure)
                        .monospacedDigit()
                    Text(metric.shortTitle)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Scale.label)
                }
            }
            .padding(.horizontal, Theme.Spacing.xxs)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(metric.title), \(value)")
    }
}
